// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title ITIP20
 * @dev Tempo TIP-20 token interface (native stablecoins: pathUSD, AlphaUSD)
 * Tempo accounts are precompiled primitives, not smart contracts
 */
interface ITIP20 {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
    function decimals() external view returns (uint8);
    function totalSupply() external view returns (uint256);
    function balanceOf(address account) external view returns (uint256);
    function transfer(address recipient, uint256 amount) external returns (bool);
    function allowance(address owner, address spender) external view returns (uint256);
    function approve(address spender, uint256 amount) external returns (bool);
    function transferFrom(address sender, address recipient, uint256 amount) external returns (bool);
    
    // TIP-20 specific: rewards and fee sponsorship
    function transferWithMessage(address recipient, uint256 amount, bytes calldata message) external returns (bool);
}
