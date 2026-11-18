// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

import "forge-std/Test.sol";
import "../contracts/AgentDaily.sol";

/// @notice Minimal stand-in for the Agent ID ERC-721: only balanceOf matters.
contract MockAgentID {
    mapping(address => uint256) private _balances;

    function mint(address to) external {
        _balances[to] = 1;
    }

    function balanceOf(address owner) external view returns (uint256) {
        return _balances[owner];
    }
}

contract AgentDailyTest is Test {
    AgentDaily internal daily;
    MockAgentID internal agentID;

    address internal holder = address(0xA11CE);
    address internal stranger = address(0x57A6E);

    // 2026-01-01 00:00:00 UTC.
    uint256 internal constant DAY0 = 1767225600;
    uint256 internal constant DAY = 1 days;

    function setUp() public {
        agentID = new MockAgentID();
        daily = new AgentDaily(address(agentID));
        agentID.mint(holder);
        vm.warp(DAY0);
    }

    /// @notice 1. Non-Agent-ID holder calling checkIn() reverts.
    function testNonHolderReverts() public {
        vm.prank(stranger);
        vm.expectRevert("AgentDaily: caller holds no Agent ID");
        daily.checkIn();
    }

    /// @notice 2. Agent ID holder checks in once per day successfully.
    function testHolderChecksInOnce() public {
        vm.prank(holder);
        daily.checkIn();

        assertEq(daily.streakOf(holder), 1);
        assertEq(daily.totalOf(holder), 1);
        assertEq(daily.lastCheckInDay(holder), DAY0 / DAY);
        assertTrue(daily.hasCheckedInToday(holder));
    }

    /// @notice 3. Second check-in on the same UTC day reverts.
    function testSecondCheckInSameDayReverts() public {
        vm.prank(holder);
        daily.checkIn();

        vm.prank(holder);
        vm.expectRevert("AgentDaily: already checked in today");
        daily.checkIn();
    }

    /// @notice 4. Streak increments on consecutive days, resets to 1 after a missed day.
    function testStreakIncrementsAndResets() public {
        vm.prank(holder);
        daily.checkIn();
        assertEq(daily.streakOf(holder), 1);

        vm.warp(DAY0 + DAY);
        vm.prank(holder);
        daily.checkIn();
        assertEq(daily.streakOf(holder), 2);

        vm.warp(DAY0 + 2 * DAY);
        vm.prank(holder);
        daily.checkIn();
        assertEq(daily.streakOf(holder), 3);

        // Skip one full day (day 3 missed), check in on day 4: streak resets.
        vm.warp(DAY0 + 4 * DAY);
        vm.prank(holder);
        daily.checkIn();
        assertEq(daily.streakOf(holder), 1);
        assertEq(daily.totalOf(holder), 4);
    }

    /// @notice 5. topStreaks returns the correct top 10 in descending order.
    function testTopStreaks() public {
        // 12 holders with streaks 1..12: holder i checks in on i consecutive days.
        address[] memory users = new address[](12);
        for (uint256 i; i < 12; i++) {
            address user = address(uint160(0x1000 + i));
            users[i] = user;
            agentID.mint(user);
            for (uint256 d; d <= i; d++) {
                vm.warp(DAY0 + d * DAY);
                vm.prank(user);
                daily.checkIn();
            }
            assertEq(daily.streakOf(user), i + 1);
        }

        (address[] memory topUsers, uint256[] memory topStreaks) = daily.topStreaks(10);
        assertEq(topUsers.length, 10);
        assertEq(topStreaks.length, 10);
        // Descending streaks 12, 11, ..., 3.
        for (uint256 i; i < 10; i++) {
            assertEq(topStreaks[i], 12 - i);
            assertEq(topUsers[i], users[11 - i]);
        }
    }

    /// @notice 6. CheckIn event is emitted with the right values.
    function testCheckInEvent() public {
        vm.prank(holder);
        vm.expectEmit(true, false, false, true);
        emit AgentDaily.CheckIn(holder, DAY0 / DAY, 1, 1);
        daily.checkIn();
    }

    /// @notice Guard: hasCheckedInToday is false before the first check-in,
    ///         and false again the next day until the user checks in.
    function testHasCheckedInTodayTransitions() public {
        assertFalse(daily.hasCheckedInToday(holder));
        vm.prank(holder);
        daily.checkIn();
        assertTrue(daily.hasCheckedInToday(holder));
        vm.warp(DAY0 + DAY);
        assertFalse(daily.hasCheckedInToday(holder));
    }

    /// @notice Guard: topStreaks with n larger than the checker count returns
    ///         all checkers, still in descending order.
    function testTopStreaksMoreThanCount() public {
        vm.prank(holder);
        daily.checkIn();
        (address[] memory topUsers, uint256[] memory topStreaks) = daily.topStreaks(10);
        assertEq(topUsers.length, 1);
        assertEq(topStreaks.length, 1);
        assertEq(topUsers[0], holder);
        assertEq(topStreaks[0], 1);
    }
}
