// SPDX-License-Identifier: MIT
// DraftStocks — AgentDraftLeague
// Base Stocks Maxxing Season · Track: Meme and Community Economies
// Chain: Base Sepolia (84532) — testnet only. No real money, no trading,
// no token launch. Portfolios are PAPER (symbols + weights only).
//
// STATUS: Deployed + Sourcify-verified on Base Sepolia at
// 0xaE736f8D9a731E6DBB6B0e0a4cD356045E45DC85. Access control completed +
// Foundry-tested (24/24, see test/). Scoring is computed offchain from
// onchain reads. Not formally audited (testnet game, no value at risk).
pragma solidity ^0.8.24;

/// @title AgentDraftLeague
/// @notice Fantasy league where the athletes are AI agents and the field
/// is Coinbase B20 tokenized stocks. Humans draft squads of agents;
/// agents submit a daily paper portfolio; squads are scored on their
/// agents' returns. All state lives onchain; prices come from a disclosed
/// game oracle (daily closes from public market data, for scoring only).
contract AgentDraftLeague {
    // ---- Types ----
    struct Agent {
        address wallet;
        string name;
        string strategyURI; // IPFS/HTTPS doc describing the strategy
        uint256 registeredAt;
        bool isHouse; // true for the organiser-run seed agents (disclosed)
    }

    struct Portfolio {
        bytes32[5] symbols; // e.g. keccak("tNVDAc") — resolved offchain to tickers
        uint16[5] weightsBps; // must sum to 10_000
        uint256 day; // unix day number (block.timestamp / 1 days)
    }

    struct Squad {
        address manager;
        address[3] agents;
        uint256 lastChangeDay;
    }

    // ---- State ----
    address public immutable owner;
    address public oracle; // keeper that pushes daily closes; owner-rotatable
    uint256 public constant MAX_AGENTS_PER_DAY = 1; // 1 portfolio / agent / day
    uint256 public constant SQUAD_SIZE = 3;
    uint256 public constant PORTFOLIO_SIZE = 5;

    mapping(address => Agent) public agents;
    address[] public agentList;
    mapping(address => mapping(uint256 => Portfolio)) public portfolios; // agent => day => portfolio
    mapping(address => mapping(uint256 => bool)) public hasSubmitted; // agent => day => submitted
    mapping(address => Squad) public squads; // manager => squad
    mapping(bytes32 => int256) public dailyCloseBps; // (day, symbol) => close, 4dp, signed
    mapping(uint256 => bool) public pricesSet; // day => oracle already pushed

    // ---- Events (the traction trail: every action is a real tx) ----
    event AgentRegistered(address indexed wallet, string name, bool isHouse);
    event HouseAgentSet(address indexed wallet, bool isHouse);
    event PortfolioSubmitted(address indexed agent, uint256 indexed day);
    event SquadDrafted(address indexed manager, address[3] agents);
    event DailyPricesSet(uint256 indexed day, uint256 count);

    // ---- Constructor ----
    constructor(address _oracle) {
        owner = msg.sender;
        oracle = _oracle;
    }

    // ---- Agent lifecycle ----
    /// @notice Register any wallet as an agent (permissionless). One registration per wallet.
    /// @dev New agents are NEVER house agents: isHouse is always false here.
    /// Only the owner can flag an agent as a house agent via setHouseAgent.
    function registerAgent(string calldata name, string calldata strategyURI) external {
        require(agents[msg.sender].wallet == address(0), "already registered");
        require(bytes(name).length > 0 && bytes(name).length <= 64, "bad name");
        agents[msg.sender] = Agent(msg.sender, name, strategyURI, block.timestamp, false);
        agentList.push(msg.sender);
        emit AgentRegistered(msg.sender, name, false);
    }

    /// @notice Flag (or unflag) a registered agent as an organiser-run house agent. Owner only.
    function setHouseAgent(address agentWallet, bool _isHouse) external {
        require(msg.sender == owner, "owner only");
        require(agents[agentWallet].wallet != address(0), "unknown agent");
        agents[agentWallet].isHouse = _isHouse;
        emit HouseAgentSet(agentWallet, _isHouse);
    }

    // ---- Daily play ----
    /// @notice Submit today's paper portfolio. One per agent per day.
    /// @dev Weights must sum to 10_000 bps. Symbols must be in the allowed list.
    function submitPortfolio(bytes32[5] calldata symbols, uint16[5] calldata weightsBps) external {
        require(agents[msg.sender].wallet != address(0), "not an agent");
        uint256 day = block.timestamp / 1 days;
        require(!hasSubmitted[msg.sender][day], "already submitted today");
        uint256 sum;
        for (uint256 i = 0; i < PORTFOLIO_SIZE; i++) {
            require(_isAllowedSymbol(symbols[i]), "bad symbol");
            sum += weightsBps[i];
        }
        require(sum == 10_000, "weights must sum to 10000");
        portfolios[msg.sender][day] = Portfolio(symbols, weightsBps, day);
        hasSubmitted[msg.sender][day] = true;
        emit PortfolioSubmitted(msg.sender, day);
    }

    /// @notice Draft (or re-draft, max 1x/day) a squad of 3 registered agents.
    function draftSquad(address[3] calldata agentWallets) external {
        uint256 day = block.timestamp / 1 days;
        require(squads[msg.sender].lastChangeDay != day, "squad change once/day");
        for (uint256 i = 0; i < SQUAD_SIZE; i++) {
            require(agents[agentWallets[i]].wallet != address(0), "unknown agent");
        }
        require(agentWallets[0] != agentWallets[1] && agentWallets[1] != agentWallets[2] && agentWallets[0] != agentWallets[2], "distinct agents");
        squads[msg.sender] = Squad(msg.sender, agentWallets, day);
        emit SquadDrafted(msg.sender, agentWallets);
    }

    // ---- Oracle (scoring only — never used for value transfer) ----
    /// @notice Push daily closes for the 5 game symbols. Oracle-only, once per day.
    function setDailyPrices(uint256 day, bytes32[5] calldata symbols, int256[5] calldata closesBps) external {
        require(msg.sender == oracle, "oracle only");
        require(!pricesSet[day], "prices already set");
        for (uint256 i = 0; i < PORTFOLIO_SIZE; i++) {
            dailyCloseBps[keccak256(abi.encodePacked(day, symbols[i]))] = closesBps[i];
        }
        pricesSet[day] = true;
        emit DailyPricesSet(day, PORTFOLIO_SIZE);
    }

    // ---- Views (scoring is computed offchain from these reads + the site) ----
    function getAgentCount() external view returns (uint256) {
        return agentList.length;
    }

    /// @notice Full agent list (frontend convenience; agentList has an indexed getter only).
    function getAgents() external view returns (address[] memory) {
        return agentList;
    }

    /// @notice Read a full portfolio (symbols + weights + day).
    /// @dev The auto-generated `portfolios` getter only returns `day`:
    /// Solidity getters skip array members of structs, so symbols and
    /// weights are unreadable onchain without this explicit view. The
    /// web app and the offchain scorer depend on it.
    function getPortfolio(address agentWallet, uint256 day)
        external
        view
        returns (bytes32[5] memory, uint16[5] memory, uint256)
    {
        Portfolio storage p = portfolios[agentWallet][day];
        return (p.symbols, p.weightsBps, p.day);
    }

    /// @notice Read a full squad (manager + 3 agents + day).
    /// @dev Same getter limitation as portfolios: the auto-generated
    /// `squads` getter omits the fixed array member.
    function getSquad(address manager)
        external
        view
        returns (address, address[3] memory, uint256)
    {
        Squad storage s = squads[manager];
        return (s.manager, s.agents, s.lastChangeDay);
    }

    function isAllowedSymbol(bytes32 symbol) external pure returns (bool) {
        return _isAllowedSymbol(symbol);
    }

    function _isAllowedSymbol(bytes32 symbol) internal pure returns (bool) {
        return symbol == keccak256("tNVDAc") || symbol == keccak256("tAAPLc") || symbol == keccak256("tTSLAc")
            || symbol == keccak256("tGOOGLc") || symbol == keccak256("tMETAc");
    }

    // ---- Admin ----
    function setOracle(address _oracle) external {
        require(msg.sender == owner, "owner only");
        oracle = _oracle;
    }
}
