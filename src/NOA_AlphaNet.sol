// SPDX-License-Identifier: MIT
// Compatible with OpenZeppelin Contracts ^5.6.0
pragma solidity ^0.8.27;

import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import {ERC20Upgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/ERC20Upgradeable.sol";
import {ERC20PermitUpgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20PermitUpgradeable.sol";
import {ERC20VotesUpgradeable} from "@openzeppelin/contracts-upgradeable/token/ERC20/extensions/ERC20VotesUpgradeable.sol";
import {NoncesUpgradeable} from "@openzeppelin/contracts-upgradeable/utils/NoncesUpgradeable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";

contract NOA_AlphaNet is
    ERC20Upgradeable,
    OwnableUpgradeable,
    ERC20PermitUpgradeable,
    ERC20VotesUpgradeable,
    UUPSUpgradeable
{
    struct StakeInfo {
        uint256 amount;
        uint256 unlockTime;
        uint256 multiplier;
    }

    mapping(address => StakeInfo) public stakes;
    address[] public passport_holders;
    mapping(address => bool) public isPassportHolder;
    address[] public mapers;
    mapping(address => bool) public isMaper;

    uint256 public constant MIN_STAKE_AMOUNT = 100;
    uint256 public constant MIN_MAPER_STAKE_AMOUNT = 10000;
    uint256 public constant STAKE_BASE_DAYS = 365;
    uint256 public constant TOKEN_PRICE = 0.0001 ether;
    uint256 public constant TOKENS_PER_PURCHASE = 100;

    event Staked(address indexed funder, address indexed recipient, uint256 amount, uint256 multiplier, uint256 unlockTime);
    event StakedMaper(address indexed funder, address indexed recipient, uint256 amount, uint256 multiplier, uint256 unlockTime);
    event Unstaked(address indexed staker, uint256 amount);
    event TokensPurchased(address indexed buyer, uint256 ethSpent, uint256 tokensReceived);
    event EthWithdrawn(address indexed to, uint256 amount);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(address recipient, address initialOwner) public initializer {
        __ERC20_init("NOA_AlphaNet", "NOAAL");
        __Ownable_init(initialOwner);
        __ERC20Permit_init("NOA_AlphaNet");
        __ERC20Votes_init();

        _mint(recipient, 100000 * 10 ** decimals());
    }

    // ──────────────────────────────────────────────
    //  Minting (owner only)
    // ──────────────────────────────────────────────

    function mint(address to, uint256 amount) public onlyOwner {
        _mint(to, amount);
    }

    // ──────────────────────────────────────────────
    //  Staking (caller pays, recipient gets passport)
    // ──────────────────────────────────────────────

    function stakeFor(address recipient, uint256 amount, uint256 multiplier) public {
        _stakeFor(recipient, amount, multiplier);
    }

    function stakeFor(address recipient, uint256 amount) public {
        _stakeFor(recipient, amount, 1);
    }

    function stakeFor(address recipient) public {
        _stakeFor(recipient, MIN_STAKE_AMOUNT * 10 ** decimals(), 1);
    }

    // ──────────────────────────────────────────────
    //  Maper staking (caller pays, recipient gets passport + maper seat)
    // ──────────────────────────────────────────────

    function stakeMaperFor(address recipient, uint256 amount, uint256 multiplier) public {
        _stakeMaperFor(recipient, amount, multiplier);
    }

    function stakeMaperFor(address recipient, uint256 amount) public {
        _stakeMaperFor(recipient, amount, 1);
    }

    function stakeMaperFor(address recipient) public {
        _stakeMaperFor(recipient, MIN_MAPER_STAKE_AMOUNT * 10 ** decimals(), 1);
    }

    function _stakeMaperFor(address recipient, uint256 amount, uint256 multiplier) internal {
        require(amount >= MIN_MAPER_STAKE_AMOUNT * 10 ** decimals(), "Below minimum maper stake (10k)");
        require(multiplier >= 1, "Multiplier must be >= 1");
        require(stakes[recipient].amount == 0, "Already staked");

        _transfer(msg.sender, address(this), amount);
        _recordStake(recipient, amount, multiplier);

        if (!isMaper[recipient]) {
            mapers.push(recipient);
            isMaper[recipient] = true;
        }

        emit StakedMaper(msg.sender, recipient, amount, multiplier, stakes[recipient].unlockTime);
    }

    function _stakeFor(address recipient, uint256 amount, uint256 multiplier) internal {
        require(amount >= MIN_STAKE_AMOUNT * 10 ** decimals(), "Below minimum stake");
        require(multiplier >= 1, "Multiplier must be >= 1");
        require(stakes[recipient].amount == 0, "Already staked");

        _transfer(msg.sender, address(this), amount);
        _recordStake(recipient, amount, multiplier);
    }

    function _recordStake(address recipient, uint256 amount, uint256 multiplier) internal {
        uint256 lockDays = STAKE_BASE_DAYS * multiplier;
        uint256 unlockTime = block.timestamp + (lockDays * 1 days);

        stakes[recipient] = StakeInfo({amount: amount, unlockTime: unlockTime, multiplier: multiplier});

        if (!isPassportHolder[recipient]) {
            passport_holders.push(recipient);
            isPassportHolder[recipient] = true;
        }

        emit Staked(msg.sender, recipient, amount, multiplier, unlockTime);
    }

    function unstake() public {
        StakeInfo storage info = stakes[msg.sender];
        require(info.amount > 0, "No active stake");
        require(block.timestamp >= info.unlockTime, "Stake still locked");

        uint256 amount = info.amount;
        delete stakes[msg.sender];

        _transfer(address(this), msg.sender, amount);
        emit Unstaked(msg.sender, amount);
    }

    function getPassportHolders() public view returns (address[] memory) {
        return passport_holders;
    }

    function getPassportHolderCount() public view returns (uint256) {
        return passport_holders.length;
    }

    function getMapers() public view returns (address[] memory) {
        return mapers;
    }

    function getMaperCount() public view returns (uint256) {
        return mapers.length;
    }

    // ──────────────────────────────────────────────
    //  Token purchase: 0.001 ETH → 100 NOAAL
    // ──────────────────────────────────────────────

    function buyTokens() public payable {
        require(msg.value >= TOKEN_PRICE, "Send at least 0.001 ETH");

        uint256 purchases = msg.value / TOKEN_PRICE;
        uint256 tokensToMint = purchases * TOKENS_PER_PURCHASE * 10 ** decimals();
        uint256 ethUsed = purchases * TOKEN_PRICE;
        uint256 refund = msg.value - ethUsed;

        _mint(msg.sender, tokensToMint);

        if (refund > 0) {
            payable(msg.sender).transfer(refund);
        }

        emit TokensPurchased(msg.sender, ethUsed, tokensToMint);
    }

    receive() external payable {
        this.buyTokens();
    }

    // ──────────────────────────────────────────────
    //  ETH management (owner only)
    // ──────────────────────────────────────────────

    function withdrawEth(address payable to, uint256 amount) public onlyOwner {
        require(address(this).balance >= amount, "Insufficient ETH balance");
        to.transfer(amount);
        emit EthWithdrawn(to, amount);
    }

    function withdrawAllEth(address payable to) public onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No ETH to withdraw");
        to.transfer(balance);
        emit EthWithdrawn(to, balance);
    }

    // ──────────────────────────────────────────────
    //  Votes / clock overrides
    // ──────────────────────────────────────────────

    function clock() public view override returns (uint48) {
        return uint48(block.timestamp);
    }

    // solhint-disable-next-line func-name-mixedcase
    function CLOCK_MODE() public pure override returns (string memory) {
        return "mode=timestamp";
    }

    // ──────────────────────────────────────────────
    //  UUPS upgrade authorization
    // ──────────────────────────────────────────────

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}

    // ──────────────────────────────────────────────
    //  Required overrides
    // ──────────────────────────────────────────────

    function _update(address from, address to, uint256 value)
        internal
        override(ERC20Upgradeable, ERC20VotesUpgradeable)
    {
        super._update(from, to, value);
    }

    function nonces(address owner)
        public
        view
        override(ERC20PermitUpgradeable, NoncesUpgradeable)
        returns (uint256)
    {
        return super.nonces(owner);
    }
}
