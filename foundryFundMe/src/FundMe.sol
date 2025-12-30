// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

import {PriceConverter} from "./PriceConverter.sol";
import {AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";

contract FundMe {
    /*
    Whenever I’m working with a uint256, allow me to call the functions defined inside the PriceConverter library as if they were methods on uint256 itself.
    Example Instead of PriceConverter.getUsdAmount(msg.value, priceFeed);
    We can write msg.value.getUsdAmount(priceFeed);
     */
    using PriceConverter for uint256;
    
    struct Donor {
        address donorAddress;
        uint256 amount; // in USD (18 decimals)
    }

    Donor[] public donors;
    mapping(address => uint256) public donatedAmount;
    mapping(address => uint256) private donorIndex;

    address public owner;
    AggregatorV3Interface public priceFeed;

    event Funded(address indexed donor, uint256 usdAmount, uint256 ethSent);
    event Withdrawn(
        address indexed owner,
        uint256 usdAmount,
        uint256 ethAmount
    );

    constructor(address _priceFeed) {
        owner = msg.sender;
        priceFeed = AggregatorV3Interface(_priceFeed);
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only the owner can withdraw funds");
        _;
    }

    function fund(uint256 _amountInUsd) public payable {
        uint256 requiredEth = PriceConverter.getEthAmount(
            _amountInUsd,
            priceFeed
        );
        require(msg.value >= requiredEth, "Not enough ETH sent");

        donatedAmount[msg.sender] += _amountInUsd;

        if (donorIndex[msg.sender] == 0 && donors.length == 0) {
            donors.push(Donor(msg.sender, _amountInUsd));
            donorIndex[msg.sender] = donors.length;
        } else if (donorIndex[msg.sender] == 0) {
            donors.push(Donor(msg.sender, _amountInUsd));
            donorIndex[msg.sender] = donors.length;
        } else {
            donors[donorIndex[msg.sender] - 1].amount += _amountInUsd;
        }

        emit Funded(msg.sender, _amountInUsd, msg.value);
    }

    function withdrawFunds(uint256 _amountInUsd) public onlyOwner {
        uint256 contractEthBalance = address(this).balance;
        uint256 contractUsdBalance = PriceConverter.getUsdAmount(
            contractEthBalance,
            priceFeed
        );
        require(contractUsdBalance >= _amountInUsd, "Not enough funds");

        uint256 ethToWithdraw = PriceConverter.getEthAmount(
            _amountInUsd,
            priceFeed
        );
        payable(msg.sender).transfer(ethToWithdraw);

        emit Withdrawn(msg.sender, _amountInUsd, ethToWithdraw);
    }

    function getContractBalance() public view returns (uint256) {
        return address(this).balance;
    }

    function getDonors() public view returns (Donor[] memory) {
        return donors;
    }

    function getDonorAmount(address _donor) public view returns (uint256) {
        return donatedAmount[_donor];
    }
}
