// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.28;

import { AggregatorV3Interface} from "./interfaces/AggregatorV3Interface.sol";

library PriceConverter {
    function getPrice(
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        (, int price, , , ) = priceFeed.latestRoundData();
        return uint256(price) * 1e10; // convert 8 decimals to 18
    }

    function getEthAmount(
        uint256 usdAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed);
        return (usdAmount * 1e18) / ethPrice; // convert USD to wei
    }

    // Convert ETH amount (wei) to USD
    function getUsdAmount(
        uint256 ethAmount,
        AggregatorV3Interface priceFeed
    ) internal view returns (uint256) {
        uint256 ethPrice = getPrice(priceFeed); // price in USD with 18 decimals
        return (ethAmount * ethPrice) / 1e18; // result in USD with 18 decimals
    }
}
