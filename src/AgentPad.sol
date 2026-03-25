// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITIP20} from "./interfaces/ITIP20.sol";

/**
 * @title AgentPad
 * @dev Launchpad for agents to raise funds using native TIP-20 stablecoins
 * Uses Tempo's native architecture:
 * - TIP-20 tokens (pathUSD, AlphaUSD) directly
 * - Agent identity = Tempo wallet addresses
 * - Native fee sponsorship & batch transactions
 */
contract AgentPad {
    struct Launch {
        address agent;
        address tip20Token;
        uint256 targetAmount;
        uint256 minContribution;
        uint256 maxContribution;
        uint256 raisedAmount;
        uint256 vestingPeriod;
        uint256 deadline;
        bool active;
        bool claimed;
        uint256 contributionCount;
    }

    struct Contribution {
        address contributor;
        uint256 amount;
        uint256 timestamp;
    }

    mapping(uint256 => Launch) public launches;
    mapping(uint256 => mapping(address => Contribution[])) public contributions;
    mapping(uint256 => mapping(address => uint256)) public contributorAmounts;
    
    uint256 public launchCount;
    address public admin;

    event LaunchCreated(
        uint256 indexed launchId,
        address indexed agent,
        address token,
        uint256 target,
        uint256 deadline
    );
    event Contributed(
        uint256 indexed launchId,
        address indexed contributor,
        uint256 amount
    );
    event FundsClaimed(uint256 indexed launchId, address indexed agent, uint256 amount);
    event LaunchEnded(uint256 indexed launchId, bool success);

    error InvalidTarget();
    error LaunchNotActive();
    error ContributionTooSmall();
    error ContributionTooLarge();
    error DeadlinePassed();
    error OnlyAgent();
    error OnlyAdmin();
    error TransferFailed();

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        if (msg.sender != admin) revert OnlyAdmin();
        _;
    }

    /**
     * @dev Create a new funding launch for an agent
     * @param tip20Token Address of TIP-20 stablecoin (e.g., pathUSD, AlphaUSD)
     * @param targetAmount Target funding amount in token units
     * @param minContribution Minimum per contribution
     * @param maxContribution Maximum per contribution
     * @param vestingPeriod seconds for vesting after launch ends
     * @param durationSeconds Launch duration in seconds
     */
    function createLaunch(
        address tip20Token,
        uint256 targetAmount,
        uint256 minContribution,
        uint256 maxContribution,
        uint256 vestingPeriod,
        uint256 durationSeconds
    ) external returns (uint256) {
        if (targetAmount == 0) revert InvalidTarget();
        if (minContribution >= maxContribution) revert InvalidTarget();

        launchCount++;
        uint256 launchId = launchCount;

        launches[launchId] = Launch({
            agent: msg.sender,
            tip20Token: tip20Token,
            targetAmount: targetAmount,
            minContribution: minContribution,
            maxContribution: maxContribution,
            raisedAmount: 0,
            vestingPeriod: vestingPeriod,
            deadline: block.timestamp + durationSeconds,
            active: true,
            claimed: false,
            contributionCount: 0
        });

        emit LaunchCreated(launchId, msg.sender, tip20Token, targetAmount, launches[launchId].deadline);
        return launchId;
    }

    /**
     * @dev Contribute to a launch using TIP-20 tokens
     * Tempo's native fee sponsorship applies here (no gas needed from user)
     */
    function contribute(uint256 launchId) external payable {
        Launch storage launch = launches[launchId];
        
        if (!launch.active) revert LaunchNotActive();
        if (block.timestamp > launch.deadline) revert DeadlinePassed();
        
        // Get contribution amount from message (Tempo native)
        uint256 contributionAmount;
        // In Tempo's native implementation, this would extract from the transaction
        // For now, assume msg.value or a separate parameter
        contributionAmount = launch.minContribution; // Placeholder

        if (contributionAmount < launch.minContribution) revert ContributionTooSmall();
        if (contributionAmount > launch.maxContribution) revert ContributionTooLarge();
        if (launch.raisedAmount + contributionAmount > launch.targetAmount) revert ContributionTooSmall();

        // Transfer TIP-20 tokens from contributor
        ITIP20 token = ITIP20(launch.tip20Token);
        if (!token.transferFrom(msg.sender, address(this), contributionAmount)) {
            revert TransferFailed();
        }

        launch.raisedAmount += contributionAmount;
        launch.contributionCount++;
        
        contributions[launchId][msg.sender].push(Contribution({
            contributor: msg.sender,
            amount: contributionAmount,
            timestamp: block.timestamp
        }));

        contributorAmounts[launchId][msg.sender] += contributionAmount;

        emit Contributed(launchId, msg.sender, contributionAmount);

        // Check if target reached
        if (launch.raisedAmount >= launch.targetAmount) {
            launch.active = false;
            emit LaunchEnded(launchId, true);
        }
    }

    /**
     * @dev Agent claims funds after successful launch
     */
    function claimFunds(uint256 launchId) external {
        Launch storage launch = launches[launchId];
        
        if (launch.agent != msg.sender) revert OnlyAgent();
        if (launch.claimed) revert LaunchNotActive();
        if (block.timestamp <= launch.deadline + launch.vestingPeriod) revert DeadlinePassed();

        uint256 amountToClaim = launch.raisedAmount;
        launch.claimed = true;

        ITIP20 token = ITIP20(launch.tip20Token);
        if (!token.transfer(launch.agent, amountToClaim)) {
            revert TransferFailed();
        }

        emit FundsClaimed(launchId, launch.agent, amountToClaim);
    }

    /**
     * @dev Get launch details
     */
    function getLaunch(uint256 launchId) external view returns (Launch memory) {
        return launches[launchId];
    }

    /**
     * @dev Check if launch is successful (target met)
     */
    function isSuccessful(uint256 launchId) external view returns (bool) {
        Launch storage launch = launches[launchId];
        return !launch.active && launch.raisedAmount >= launch.targetAmount;
    }

    // Tempo-specific features:
    // - Fee sponsorship is native to protocol (users don't pay gas)
    // - Batch transactions supported natively
    // - TIP-20 tokens have built-in messaging capability
}
