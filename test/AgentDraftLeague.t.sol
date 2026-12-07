// SPDX-License-Identifier: MIT
// DraftStocks — AgentDraftLeague unit tests (Foundry / forge-std).
pragma solidity ^0.8.24;

import "forge-std/Test.sol";
import "../contracts/AgentDraftLeague.sol";

contract AgentDraftLeagueTest is Test {
    AgentDraftLeague public league;
    address public oracle;
    address public alice;
    address public bob;
    address public carol;
    address public dave;

    bytes32 public constant NVDA = keccak256("tNVDAc");
    bytes32 public constant AAPL = keccak256("tAAPLc");
    bytes32 public constant TSLA = keccak256("tTSLAc");
    bytes32 public constant GOOGL = keccak256("tGOOGLc");
    bytes32 public constant META = keccak256("tMETAc");

    function setUp() public {
        oracle = makeAddr("oracle");
        alice = makeAddr("alice");
        bob = makeAddr("bob");
        carol = makeAddr("carol");
        dave = makeAddr("dave");
        league = new AgentDraftLeague(oracle);
        // Move off unix day 0 so day-0 edge cases cannot hide bugs.
        vm.warp(1_700_000_000);
    }

    function _symbols() internal pure returns (bytes32[5] memory) {
        return [NVDA, AAPL, TSLA, GOOGL, META];
    }

    function _weights() internal pure returns (uint16[5] memory) {
        return [uint16(4000), uint16(2500), uint16(1500), uint16(1000), uint16(1000)];
    }

    // ---- registerAgent ----
    function testRegisterAgent() public {
        vm.prank(alice);
        league.registerAgent("Momentum Max", "ipfs://x");
        (address w, string memory n, , , bool house) = league.agents(alice);
        assertEq(w, alice);
        assertEq(n, "Momentum Max");
        assertFalse(house, "new agent must never be a house agent");
        assertEq(league.getAgentCount(), 1);
    }

    function testRegisterAgentDuplicateReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(alice);
        vm.expectRevert("already registered");
        league.registerAgent("A2", "");
    }

    function testRegisterAgentBadNameReverts() public {
        vm.prank(alice);
        vm.expectRevert("bad name");
        league.registerAgent("", "");
        vm.prank(bob);
        vm.expectRevert("bad name");
        league.registerAgent(
            "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa", ""
        );
    }

    // ---- setHouseAgent (owner-only) ----
    function testSetHouseAgentOwnerOnly() public {
        vm.prank(alice);
        league.registerAgent("Momentum Max", "");
        // Non-owner cannot flag.
        vm.prank(bob);
        vm.expectRevert("owner only");
        league.setHouseAgent(alice, true);
        // Owner can.
        league.setHouseAgent(alice, true);
        (,,,, bool house) = league.agents(alice);
        assertTrue(house);
        // Owner can unflag.
        league.setHouseAgent(alice, false);
        (,,,, bool house2) = league.agents(alice);
        assertFalse(house2);
    }

    function testSetHouseAgentUnknownReverts() public {
        vm.expectRevert("unknown agent");
        league.setHouseAgent(alice, true);
    }

    // ---- submitPortfolio ----
    function testSubmitPortfolio() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(alice);
        league.submitPortfolio(_symbols(), _weights());
        assertTrue(league.hasSubmitted(alice, block.timestamp / 1 days));
    }

    function testSubmitPortfolioDuplicateSameDayReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(alice);
        league.submitPortfolio(_symbols(), _weights());
        vm.prank(alice);
        vm.expectRevert("already submitted today");
        league.submitPortfolio(_symbols(), _weights());
    }

    function testSubmitPortfolioNextDayOk() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(alice);
        league.submitPortfolio(_symbols(), _weights());
        vm.warp(block.timestamp + 1 days);
        vm.prank(alice);
        league.submitPortfolio(_symbols(), _weights());
        assertTrue(league.hasSubmitted(alice, block.timestamp / 1 days));
    }

    function testSubmitPortfolioBadWeightsReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        uint16[5] memory bad = [uint16(5000), uint16(2500), uint16(1500), uint16(1000), uint16(1000)];
        vm.prank(alice);
        vm.expectRevert("weights must sum to 10000");
        league.submitPortfolio(_symbols(), bad);
    }

    function testSubmitPortfolioBadSymbolReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        bytes32[5] memory bad = [keccak256("tFAKEc"), AAPL, TSLA, GOOGL, META];
        vm.prank(alice);
        vm.expectRevert("bad symbol");
        league.submitPortfolio(bad, _weights());
    }

    function testSubmitPortfolioNotAgentReverts() public {
        vm.prank(alice);
        vm.expectRevert("not an agent");
        league.submitPortfolio(_symbols(), _weights());
    }

    // ---- getPortfolio (explicit view: auto-getter omits array members) ----
    function testGetPortfolioReturnsFullPortfolio() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(alice);
        league.submitPortfolio(_symbols(), _weights());
        uint256 day = block.timestamp / 1 days;
        (bytes32[5] memory syms, uint16[5] memory w, uint256 d) = league.getPortfolio(alice, day);
        assertEq(d, day);
        assertEq(syms[0], NVDA);
        assertEq(syms[1], AAPL);
        assertEq(syms[2], TSLA);
        assertEq(syms[3], GOOGL);
        assertEq(syms[4], META);
        assertEq(w[0], 4000);
        assertEq(w[1], 2500);
        assertEq(w[2], 1500);
        assertEq(w[3], 1000);
        assertEq(w[4], 1000);
    }

    function testGetPortfolioUnsubmittedIsEmpty() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        uint256 day = block.timestamp / 1 days;
        (bytes32[5] memory syms, uint16[5] memory w, uint256 d) = league.getPortfolio(alice, day);
        assertEq(d, 0);
        assertEq(syms[0], bytes32(0));
        assertEq(w[0], 0);
    }

    function testGetSquadReturnsMembers() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(bob);
        league.registerAgent("B", "");
        vm.prank(carol);
        league.registerAgent("C", "");
        address[3] memory squad = [alice, bob, carol];
        vm.prank(dave);
        league.draftSquad(squad);
        (address mgr, address[3] memory members, uint256 day) = league.getSquad(dave);
        assertEq(mgr, dave);
        assertEq(members[0], alice);
        assertEq(members[1], bob);
        assertEq(members[2], carol);
        assertEq(day, block.timestamp / 1 days);
    }

    function testIsAllowedSymbol() public view {
        assertTrue(league.isAllowedSymbol(NVDA));
        assertTrue(league.isAllowedSymbol(META));
        assertFalse(league.isAllowedSymbol(keccak256("tFAKEc")));
    }

    // ---- draftSquad ----
    function testDraftSquad() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(bob);
        league.registerAgent("B", "");
        vm.prank(carol);
        league.registerAgent("C", "");
        address[3] memory squad = [alice, bob, carol];
        vm.prank(dave);
        league.draftSquad(squad);
        // NOTE: the auto-getter for Squad omits the fixed array member.
        (address mgr, uint256 day) = league.squads(dave);
        assertEq(mgr, dave);
        assertEq(day, block.timestamp / 1 days);
    }

    function testDraftSquadUnknownAgentReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        address[3] memory squad = [alice, bob, carol]; // bob, carol unregistered
        vm.prank(dave);
        vm.expectRevert("unknown agent");
        league.draftSquad(squad);
    }

    function testDraftSquadDuplicateAgentsReverts() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(bob);
        league.registerAgent("B", "");
        address[3] memory squad = [alice, alice, bob];
        vm.prank(dave);
        vm.expectRevert("distinct agents");
        league.draftSquad(squad);
    }

    function testDraftSquadOncePerDay() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(bob);
        league.registerAgent("B", "");
        vm.prank(carol);
        league.registerAgent("C", "");
        address[3] memory squad = [alice, bob, carol];
        vm.prank(dave);
        league.draftSquad(squad);
        vm.prank(dave);
        vm.expectRevert("squad change once/day");
        league.draftSquad(squad);
        vm.warp(block.timestamp + 1 days);
        vm.prank(dave);
        league.draftSquad(squad); // next day OK
    }

    // ---- setDailyPrices (oracle) ----
    function testSetDailyPrices() public {
        uint256 day = block.timestamp / 1 days;
        int256[5] memory closes = [int256(18750), int256(25900), int256(33300), int256(17800), int256(51200)];
        vm.prank(oracle);
        league.setDailyPrices(day, _symbols(), closes);
        assertTrue(league.pricesSet(day));
        bytes32 key = keccak256(abi.encodePacked(day, NVDA));
        assertEq(league.dailyCloseBps(key), 18750);
    }

    function testSetDailyPricesNonOracleReverts() public {
        uint256 day = block.timestamp / 1 days;
        int256[5] memory closes = [int256(1), int256(1), int256(1), int256(1), int256(1)];
        vm.prank(alice);
        vm.expectRevert("oracle only");
        league.setDailyPrices(day, _symbols(), closes);
    }

    function testSetDailyPricesDoubleSetReverts() public {
        uint256 day = block.timestamp / 1 days;
        int256[5] memory closes = [int256(1), int256(1), int256(1), int256(1), int256(1)];
        vm.prank(oracle);
        league.setDailyPrices(day, _symbols(), closes);
        vm.prank(oracle);
        vm.expectRevert("prices already set");
        league.setDailyPrices(day, _symbols(), closes);
    }

    // ---- setOracle ----
    function testSetOracleOwnerOnly() public {
        address newOracle = makeAddr("oracle2");
        vm.prank(alice);
        vm.expectRevert("owner only");
        league.setOracle(newOracle);
        league.setOracle(newOracle);
        assertEq(league.oracle(), newOracle);
    }

    // ---- getAgents ----
    function testGetAgents() public {
        vm.prank(alice);
        league.registerAgent("A", "");
        vm.prank(bob);
        league.registerAgent("B", "");
        address[] memory list = league.getAgents();
        assertEq(list.length, 2);
        assertEq(list[0], alice);
        assertEq(list[1], bob);
    }
}
