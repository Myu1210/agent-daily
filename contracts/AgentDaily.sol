// SPDX-License-Identifier: MIT
pragma solidity 0.8.28;

/// @notice Minimal interface of the SPACE ID Agent ID (ERC-721) contract.
/// @dev Only balanceOf is needed: an address holds an Agent ID iff
///      balanceOf(address) > 0.
interface IAgentID {
    function balanceOf(address owner) external view returns (uint256);
}

/// @title AgentDaily
/// @notice Free daily check-in for Agent ID holders on BNB Chain.
/// @dev No token, no fees, no owner/admin functions, no pausing, no minting.
///      Fully immutable. One check-in per address per UTC day. Streaks count
///      consecutive UTC days and reset to 1 after a missed day.
contract AgentDaily {
    /// @notice The Agent ID contract (SPACE ID, BNB Chain).
    IAgentID public immutable agentID;

    /// @notice Last UTC day (block.timestamp / 1 days) an address checked in.
    mapping(address => uint256) private _lastCheckInDay;
    /// @notice Current consecutive-day streak per address.
    mapping(address => uint256) private _streak;
    /// @notice Total check-ins per address.
    mapping(address => uint256) private _totalCheckIns;

    /// @notice Every address that has ever checked in (for the leaderboard).
    address[] private _checkers;

    /// @notice Emitted on every successful check-in.
    /// @param user The address that checked in.
    /// @param day The UTC day of the check-in (block.timestamp / 1 days).
    /// @param streak The user's streak after this check-in.
    /// @param total The user's total check-ins after this check-in.
    event CheckIn(address indexed user, uint256 day, uint256 streak, uint256 total);

    /// @param _agentID Address of the Agent ID ERC-721 contract.
    constructor(address _agentID) {
        agentID = IAgentID(_agentID);
    }

    /// @notice Check in for today. Caller must hold an Agent ID and must not
    ///         have checked in already today (UTC day).
    function checkIn() external {
        require(agentID.balanceOf(msg.sender) > 0, "AgentDaily: caller holds no Agent ID");

        uint256 day = block.timestamp / 1 days;
        uint256 prevDay = _lastCheckInDay[msg.sender];
        require(prevDay != day || _totalCheckIns[msg.sender] == 0, "AgentDaily: already checked in today");

        // Consecutive day keeps the streak going; a missed day resets to 1.
        uint256 newStreak = (prevDay != 0 && prevDay + 1 == day) ? _streak[msg.sender] + 1 : 1;

        if (_totalCheckIns[msg.sender] == 0) {
            _checkers.push(msg.sender);
        }
        _streak[msg.sender] = newStreak;
        _lastCheckInDay[msg.sender] = day;
        _totalCheckIns[msg.sender] += 1;

        emit CheckIn(msg.sender, day, newStreak, _totalCheckIns[msg.sender]);
    }

    /// @notice Current streak of `user`.
    function streakOf(address user) external view returns (uint256) {
        return _streak[user];
    }

    /// @notice Total check-ins of `user`.
    function totalOf(address user) external view returns (uint256) {
        return _totalCheckIns[user];
    }

    /// @notice Last UTC day `user` checked in (0 if never).
    function lastCheckInDay(address user) external view returns (uint256) {
        return _lastCheckInDay[user];
    }

    /// @notice Whether `user` has already checked in today (UTC day).
    function hasCheckedInToday(address user) external view returns (bool) {
        return _totalCheckIns[user] > 0 && _lastCheckInDay[user] == block.timestamp / 1 days;
    }

    /// @notice Top `n` addresses by streak, in descending order.
    /// @dev Simple selection sort over the checkers list; a view only, so
    ///      gas cost does not matter. Returns fewer than `n` entries when
    ///      fewer addresses have ever checked in.
    function topStreaks(uint8 n)
        external
        view
        returns (address[] memory users, uint256[] memory streaks)
    {
        uint256 count = _checkers.length;
        uint256 k = n < count ? uint256(n) : count;
        users = new address[](k);
        streaks = new uint256[](k);

        address[] memory pool = new address[](count);
        for (uint256 i; i < count; i++) {
            pool[i] = _checkers[i];
        }
        for (uint256 i; i < k; i++) {
            uint256 best = i;
            for (uint256 j = i + 1; j < count; j++) {
                if (_streak[pool[j]] > _streak[pool[best]]) {
                    best = j;
                }
            }
            (pool[i], pool[best]) = (pool[best], pool[i]);
            users[i] = pool[i];
            streaks[i] = _streak[pool[i]];
        }
    }
}
