// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";
import {PriceConverter} from "../src/PriceConverter.sol";

contract FundMeTest is Test {
    FundMe fundMe;
    DeployFundMe deployFundMe;
    address alice = address(1); // define Alice
    address bob = address(2);

    function setUp() external {
        deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();

        // Give Alice ETH to fund
        vm.deal(alice, 10 ether);
    }

    function testOwnerMsgSender() public view {
        assertEq(fundMe.owner(), msg.sender); // Checking if FundMe test is the owner.
    }

    function testFund100Usd() public {
        uint256 usdAmount = 200;

        // 1. Calculate required ETH using the contract's price feed
        uint256 requiredEth = PriceConverter.getEthAmount(
            usdAmount,
            fundMe.priceFeed()
        );

        // 2. Simulate Alice calling fund
        vm.prank(alice);
        fundMe.fund{value: requiredEth}(usdAmount);

        // 3. Check that donation is recorded
        assertEq(fundMe.donatedAmount(alice), usdAmount);
    }

    function withdrawFromMultipleFunders() public {
        uint256 usdAmount = 200;

        // 1. Calculate required ETH using the contract's price feed
        uint256 requiredEth = PriceConverter.getEthAmount(
            usdAmount,
            fundMe.priceFeed()
        );
        
        vm.prank(bob);
        fundMe.fund{value: requiredEth}(usdAmount);

        address own = fundMe.owner();
        assertEq(own, alice);
        uint256 usd = 100;

       
        vm.prank(alice);
        fundMe.withdrawFunds(usd);
        uint256 bal = fundMe.getContractBalance();
        assertEq(bal, 100);
    }
}
