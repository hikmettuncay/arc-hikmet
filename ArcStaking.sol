// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/security/ReentrancyGuard.sol";

/**
 * @title ArcStaking
 * @dev Basit USDC staking kontratı - Arc testnet'te kullanılmak üzere
 * Kullanıcılar USDC yatırabilir ve sabit APY kazanabilirler
 */

interface IUSDC is IERC20 {
    function decimals() external view returns (uint8);
}

contract ArcStaking is Ownable, ReentrancyGuard {
    // USDC token contract adresi (Arc testnet'te ayarlanacak)
    IUSDC public usdc;
    
    // Staking parametreleri
    uint256 public constant APY = 12; // %12 yıllık verim
    uint256 public constant YEAR = 365 days;
    
    // Stake bilgileri
    struct Stake {
        uint256 amount;
        uint256 startTime;
        uint256 lastClaimedTime;
    }
    
    mapping(address => Stake) public stakes;
    uint256 public totalStaked;
    
    // Events
    event Staked(address indexed user, uint256 amount, uint256 timestamp);
    event Unstaked(address indexed user, uint256 amount, uint256 timestamp);
    event RewardsClaimed(address indexed user, uint256 rewards, uint256 timestamp);
    
    // Constructor
    constructor(address _usdc) {
        usdc = IUSDC(_usdc);
    }
    
    /**
     * @dev USDC stake et
     * @param amount Stake edilecek USDC miktarı
     */
    function stake(uint256 amount) external nonReentrant {
        require(amount > 0, "Amount must be greater than 0");
        
        // USDC'yi kontrata transfer et
        require(
            usdc.transferFrom(msg.sender, address(this), amount),
            "Transfer failed"
        );
        
        // Eğer kullanıcı daha önce stake etmişse, rewards'ü claim et
        if (stakes[msg.sender].amount > 0) {
            _claimRewards(msg.sender);
        }
        
        // Stake'ı güncelle
        stakes[msg.sender].amount += amount;
        stakes[msg.sender].startTime = block.timestamp;
        stakes[msg.sender].lastClaimedTime = block.timestamp;
        
        totalStaked += amount;
        
        emit Staked(msg.sender, amount, block.timestamp);
    }
    
    /**
     * @dev USDC'yi unstake et
     * @param amount Unstake edilecek USDC miktarı
     */
    function unstake(uint256 amount) external nonReentrant {
        require(stakes[msg.sender].amount >= amount, "Insufficient stake");
        require(amount > 0, "Amount must be greater than 0");
        
        // Rewards'ü claim et
        _claimRewards(msg.sender);
        
        // Stake'ı güncelle
        stakes[msg.sender].amount -= amount;
        totalStaked -= amount;
        
        // USDC'yi geri gönder
        require(usdc.transfer(msg.sender, amount), "Transfer failed");
        
        emit Unstaked(msg.sender, amount, block.timestamp);
    }
    
    /**
     * @dev Rewards'ü hesapla
     * @param user Kullanıcı adresi
     * @return Kazanılan rewards miktarı
     */
    function calculateRewards(address user) public view returns (uint256) {
        Stake memory userStake = stakes[user];
        
        if (userStake.amount == 0) {
            return 0;
        }
        
        uint256 timePassed = block.timestamp - userStake.lastClaimedTime;
        uint256 rewards = (userStake.amount * APY * timePassed) / (100 * YEAR);
        
        return rewards;
    }
    
    /**
     * @dev Rewards'ü claim et
     */
    function claimRewards() external nonReentrant {
        require(stakes[msg.sender].amount > 0, "No stake found");
        _claimRewards(msg.sender);
    }
    
    /**
     * @dev Internal rewards claim fonksiyonu
     */
    function _claimRewards(address user) internal {
        uint256 rewards = calculateRewards(user);
        
        if (rewards > 0) {
            stakes[user].lastClaimedTime = block.timestamp;
            require(usdc.transfer(user, rewards), "Reward transfer failed");
            emit RewardsClaimed(user, rewards, block.timestamp);
        }
    }
    
    /**
     * @dev Kullanıcının stake ve pending rewards'ünü görüntüle
     */
    function getUserInfo(address user) external view returns (
        uint256 stakedAmount,
        uint256 pendingRewards,
        uint256 stakeSinceTimestamp
    ) {
        Stake memory userStake = stakes[user];
        return (
            userStake.amount,
            calculateRewards(user),
            userStake.startTime
        );
    }
    
    /**
     * @dev Owner'ın USDC geri çekmesi (acil durum için)
     */
    function emergencyWithdraw() external onlyOwner {
        uint256 balance = usdc.balanceOf(address(this));
        require(usdc.transfer(owner(), balance), "Transfer failed");
    }
}
