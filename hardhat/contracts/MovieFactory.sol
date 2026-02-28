// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "./MovieFunding.sol";

contract MovieFactory {

    address[] public deployedMovies;

    event MovieCreated(address movieAddress, address producer);

    function createMovie(
        uint256 _targetRaise,
        uint256 _tokenPrice,
        uint256 _duration,
        uint256 _totalTokenSupply
    ) public {

        MovieFunding newMovie = new MovieFunding(
            msg.sender,            // producer
            _targetRaise,
            _tokenPrice,
            _duration,
            _totalTokenSupply
        );

        deployedMovies.push(address(newMovie));

        emit MovieCreated(address(newMovie), msg.sender);
    }

    function getAllMovies() public view returns (address[] memory) {
        return deployedMovies;
  }
}