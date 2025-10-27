// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Script} from "forge-std/Script.sol";
import {FundMe} from "../src/FundMe.sol";
import {HelperFunction} from "./HelperFunction.s.sol";

contract DeployFundMe is Script {
        function run() external returns(FundMe){

        HelperFunction helperFunciton= new HelperFunction();

        address ethpricefeed=helperFunciton.activeNetworkConfig();


             vm.startBroadcast();
             FundMe c=new FundMe(ethpricefeed);
             vm.stopBroadcast();
             return c;

        }

}