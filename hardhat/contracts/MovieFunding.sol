// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MovieFunding {

    // ===== BASIC INFO =====
    address public producer;
    uint256 public targetRaise;
    uint256 public totalRaised;
    uint256 public tokenPrice;
    uint256 public deadline;
    uint256 public totalTokenSupply;
    uint256 public totalTokensSold;

    // ===== REVENUE =====
    uint256 public totalRevenueDeposited;

    // ===== INVESTOR DATA =====
    mapping(address => uint256) public tokensOwned;
    mapping(address => uint256) public revenueClaimed;

    // ===== EVENTS =====
    event Invested(address investor, uint256 amount, uint256 tokens);
    event RevenueDeposited(uint256 totalAmount);
    event RevenueClaimed(address investor, uint256 amount);

    constructor(
        address _producer,
        uint256 _targetRaise,
        uint256 _tokenPrice,
        uint256 _duration,
        uint256 _totalTokenSupply
    ) {
        producer = _producer; // ✅ FIXED
        targetRaise = _targetRaise;
        tokenPrice = _tokenPrice;
        deadline = block.timestamp + _duration;
        totalTokenSupply = _totalTokenSupply;
    }

    // ===== INVEST =====
    function invest() external payable {
        require(block.timestamp < deadline, "Funding ended");
        require(msg.value > 0, "Send BNB");
        require(totalRaised < targetRaise, "Target reached");

        uint256 tokens = msg.value / tokenPrice;
        require(tokens > 0, "Too small amount");
        require(totalTokensSold + tokens <= totalTokenSupply, "Not enough tokens left");

        tokensOwned[msg.sender] += tokens;
        totalRaised += msg.value;
        totalTokensSold += tokens;

        emit Invested(msg.sender, msg.value, tokens);
    }

    // ===== DEPOSIT REVENUE (75% Producer / 25% Investors) =====
    function depositRevenue() external payable {
        require(msg.sender == producer, "Only producer");
        require(msg.value > 0, "Send revenue");

        uint256 producerShare = (msg.value * 75) / 100;
        uint256 investorShare = (msg.value * 25) / 100;

        totalRevenueDeposited += investorShare;

        payable(producer).transfer(producerShare);

        emit RevenueDeposited(msg.value);
    }

    // ===== CALCULATE CLAIMABLE =====
    function getClaimableRevenue(address user) public view returns (uint256) {
        uint256 userTokens = tokensOwned[user];
        if (userTokens == 0 || totalTokensSold == 0) return 0;

        uint256 totalShare =
            (userTokens * totalRevenueDeposited) / totalTokensSold;

        uint256 alreadyClaimed = revenueClaimed[user];

        if (totalShare <= alreadyClaimed) return 0;

        return totalShare - alreadyClaimed;
    }

    // ===== CLAIM REVENUE =====
    function claimRevenue() external {
        uint256 claimable = getClaimableRevenue(msg.sender);
        require(claimable > 0, "Nothing to claim");

        revenueClaimed[msg.sender] += claimable;
        payable(msg.sender).transfer(claimable);

        emit RevenueClaimed(msg.sender, claimable);
    }

    // ===== HELPER VIEW =====
    function getMovieDetails()
        external
        view
        returns (
            address,
            uint256,
            uint256,
            uint256,
            uint256,
            uint256,
            uint256
        )
    {
        return (
            producer,
            targetRaise,
            totalRaised,
            tokenPrice,
            deadline,
            totalTokenSupply,
            totalTokensSold
        );
    }
}