// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";

// INTERFACE LOCAL (Substitui o import externo da Chainlink)
interface AggregatorV3Interface {
    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        );
}

// Interface para o  NFT
interface IEcoNFT {
    function safeMint(address to) external;
}

contract EcoStaking is ReentrancyGuard, Ownable {
    IERC20 public stakingToken;
    IEcoNFT public nftBadge;
    AggregatorV3Interface internal priceFeed;

    struct Stake {
        uint256 amount;
        uint256 timestamp;
        bool claimedNFT;
    }

    mapping(address => Stake) public stakes;

    event Staked(address indexed user, uint256 amount);

    constructor(address _token, address _nft, address _priceFeed) Ownable(msg.sender) {
        stakingToken = IERC20(_token);
        nftBadge = IEcoNFT(_nft);
        priceFeed = AggregatorV3Interface(_priceFeed);
    }

    function getLatestPrice() public view returns (uint256) {
        (,int price,,,) = priceFeed.latestRoundData();
        return uint256(price / 1e8);
    }

    function stake(uint256 _amount) external nonReentrant {
        require(_amount > 0, "Valor invalido");
        stakingToken.transferFrom(msg.sender, address(this), _amount);
        
        stakes[msg.sender].amount += _amount;
        stakes[msg.sender].timestamp = block.timestamp;

        // Regra do MVP: Stake > 100 ECO ganha NFT
        if (_amount >= 100 * 10**18 && !stakes[msg.sender].claimedNFT) {
            nftBadge.safeMint(msg.sender);
            stakes[msg.sender].claimedNFT = true;
        }

        emit Staked(msg.sender, _amount);
    }

    function withdraw() external nonReentrant {
        uint256 amount = stakes[msg.sender].amount;
        require(amount > 0, "Sem saldo");
        stakes[msg.sender].amount = 0;
        stakingToken.transfer(msg.sender, amount);
    }
}