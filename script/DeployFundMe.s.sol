// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperConfig} from "./HelperConfig.s.sol";

contract DeployFundMe is Script {
    function run() external returns (FundMe){
        // If we are on a local anvil, we want to deploy mocks!
        HelperConfig helperConfig = new HelperConfig();
        (address ethUsdPriceFeed) = helperConfig.activeNetworkConfig();

        // after we have our price feed address, we can deploy our `FundMe` contract!
        vm.startBroadcast();
       FundMe fundMe= new FundMe(ethUsdPriceFeed);
        vm.stopBroadcast();
        return fundMe;
    }
}