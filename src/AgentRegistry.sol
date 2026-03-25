// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITIP20} from "./interfaces/ITIP20.sol";

/**
 * @title AgentRegistry
 * @dev Registry for agent verification and reputation using Tempo wallet addresses
 * Agent identity = Tempo passkey-enabled wallet address (native to Tempo protocol)
 */
contract AgentRegistry {
    struct Agent {
        address wallet;
        string name;
        string url;
        bool verified;
        uint256 reputationScore;
        uint256 createdAt;
    }

    mapping(address => Agent) public agents;
    mapping(address => bool) public isAgent;
    mapping(address => uint256) public agentContributionCount;
    
    event AgentRegistered(
        address indexed agentAddress,
        string name,
        string url,
        uint256 timestamp
    );
    event AgentVerified(address indexed agentAddress);
    event ReputationUpdated(address indexed agentAddress, uint256 newScore);

    error AgentAlreadyRegistered();
    error InvalidAddress();
    error OnlyAdmin();

    address public admin;

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        if (msg.sender != admin) revert OnlyAdmin();
        _;
    }

    /**
     * @dev Register a new agent (any Tempo wallet address can register)
     * @param name Human-readable agent name
     * @param url Agent's website/docs URL
     */
    function registerAgent(string calldata name, string calldata url) external {
        if (msg.sender == address(0)) revert InvalidAddress();
        if (isAgent[msg.sender]) revert AgentAlreadyRegistered();

        agents[msg.sender] = Agent({
            wallet: msg.sender,
            name: name,
            url: url,
            verified: false,
            reputationScore: 0,
            createdAt: block.timestamp
        });

        isAgent[msg.sender] = true;
        agentContributionCount[msg.sender] = 0;

        emit AgentRegistered(msg.sender, name, url, block.timestamp);
    }

    /**
     * @dev Verify an agent (admin only)
     */
    function verifyAgent(address agentAddress) external onlyAdmin {
        if (!isAgent[agentAddress]) revert InvalidAddress();

        agents[agentAddress].verified = true;
        emit AgentVerified(agentAddress);
    }

    /**
     * @dev Update agent reputation score (admin only)
     */
    function updateReputation(address agentAddress, uint256 newScore) external onlyAdmin {
        if (!isAgent[agentAddress]) revert InvalidAddress();

        agents[agentAddress].reputationScore = newScore;
        emit ReputationUpdated(agentAddress, newScore);
    }

    /**
     * @dev Increment agent's successful contribution count
     */
    function incrementContributions(address agentAddress) external {
        if (!isAgent[agentAddress]) revert InvalidAddress();
        agentContributionCount[agentAddress]++;
    }

    /**
     * @dev Get agent details
     */
    function getAgent(address agentAddress) external view returns (Agent memory) {
        return agents[agentAddress];
    }

    /**
     * @dev Check if address is a registered agent
     */
    function checkAgent(address agentAddress) external view returns (bool, string memory, bool) {
        return (isAgent[agentAddress], agents[agentAddress].name, agents[agentAddress].verified);
    }

    // Tempo-specific: Native fee sponsorship is handled at protocol level
    // Batch transactions are supported natively by Tempo protocol
}
