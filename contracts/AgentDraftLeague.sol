// SPDX-License-Identifier: MIT
// DraftStocks — AgentDraftLeague
// Base Stocks Maxxing Season · Track: Meme and Community Economies
// Chain: Base Sepolia (84532) — testnet only. No real money, no trading,
// no token launch. Portfolios are PAPER (symbols + weights only).
//
// STATUS: SKELETON — not deployed, not audited. Functions below define the
// interface; scoring math and access control to be completed + tested
// with Foundry before deployment (see docs/PLAN.md, 6 Dec).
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
    mapping(address => Squad) public squads; // manager => squad
    mapping(bytes32 => int256) public dailyCloseBps; // (day, symbol) => close, 4dp, signed
    mapping(uint256 => bool) public pricesSet; // day => oracle already pushed

    // ---- Events (the traction trail: every action is a real tx) ----
    event AgentRegistered(address indexed wallet, string name, bool isHouse);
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
    function registerAgent(string calldata name, string calldata strategyURI, bool isHouse) external {
        require(agents[msg.sender].wallet == address(0), "already registered");
        require(bytes(name).length > 0 && bytes(name).length <= 64, "bad name");
        // NOTE: isHouse=true is only settable by owner in the final version;
        // skeleton keeps the flag visible so the rule is explicit.
        agents[msg.sender] = Agent(msg.sender, name, strategyURI, block.timestamp, isHouse);
        agentList.push(msg.sender);
        emit AgentRegistered(msg.sender, name, isHouse);
    }

    // ---- Daily play ----
    /// @notice Submit today's paper portfolio. One per agent per day.
    /// @dev Weights must sum to 10_000 bps. Symbols must be in the allowed list.
    function submitPortfolio(bytes32[5] calldata symbols, uint16[5] calldata weightsBps) external {
        require(agents[msg.sender].wallet != address(0), "not an agent");
        uint256 day = block.timestamp / 1 days;
        require(portfolios[msg.sender][day].day == 0, "already submitted today");
        uint256 sum;
        for (uint256 i = 0; i < PORTFOLIO_SIZE; i++) {
            require(_isAllowedSymbol(symbols[i]), "bad symbol");
            sum += weightsBps[i];
        }
        require(sum == 10_000, "weights must sum to 10000");
        portfolios[msg.sender][day] = Portfolio(symbols, weightsBps, day);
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
