// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

/**
 * @title MockV3Aggregator
 * @notice This contract simulates a Chainlink Price Feed for testing.
 * It allows developers to set and update prices manually.
 */
contract MockV3Aggregator {
    uint8 public decimals;
    int256 public latestAnswer;
    uint256 public latestTimestamp;
    uint256 public latestRound;
    uint256 public constant version = 4;

    mapping(uint256 => int256) public getAnswer;
    mapping(uint256 => uint256) public getTimestamp;
    mapping(uint256 => uint256) private getStartedAt;

    event AnswerUpdated(
        int256 indexed current,
        uint256 indexed roundId,
        uint256 updatedAt
    );
    event NewRound(
        uint256 indexed roundId,
        address indexed startedBy,
        uint256 startedAt
    );

    /**
     * @param _decimals Number of decimals for the mock feed (e.g., 8 for USD feeds)
     * @param _initialAnswer Initial price value to start with (e.g., 2000e8 for $2000)
     */
    constructor(uint8 _decimals, int256 _initialAnswer) {
        decimals = _decimals;
        updateAnswer(_initialAnswer);
    }

    /**
     * @notice Updates the mock price feed manually.
     * @param _answer New price value (same scale as decimals)
     */
    function updateAnswer(int256 _answer) public {
        latestRound++;
        latestAnswer = _answer;
        latestTimestamp = block.timestamp;

        getAnswer[latestRound] = _answer;
        getTimestamp[latestRound] = block.timestamp;
        getStartedAt[latestRound] = block.timestamp;

        emit AnswerUpdated(_answer, latestRound, block.timestamp);
        emit NewRound(latestRound, msg.sender, block.timestamp);
    }

    /**
     * @notice Returns the latest price data in Chainlink-style format.
     */
    function latestRoundData()
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        return (
            uint80(latestRound),
            latestAnswer,
            getStartedAt[latestRound],
            latestTimestamp,
            uint80(latestRound)
        );
    }

    /**
     * @notice Returns data for a specific historical round.
     */
    function getRoundData(
        uint80 _roundId
    )
        external
        view
        returns (
            uint80 roundId,
            int256 answer,
            uint256 startedAt,
            uint256 updatedAt,
            uint80 answeredInRound
        )
    {
        require(_roundId <= latestRound && _roundId > 0, "No data for round");
        return (
            _roundId,
            getAnswer[_roundId],
            getStartedAt[_roundId],
            getTimestamp[_roundId],
            _roundId
        );
    }
}
