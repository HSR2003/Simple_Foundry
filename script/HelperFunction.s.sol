// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;
import {Script} from "forge-std/Script.sol";
import {MockV3Aggregator} from "../test/mocks/MockV3Aggregator.sol";
contract HelperFunction is Script{
    NetworkConfig public activeNetworkConfig;
    struct NetworkConfig{
        address priceFeed;

    }

    constructor(){
        if(block.chainid==11155111){
            activeNetworkConfig=getSepoliaETHConfig();
        }else if(block.chainid==1){
            activeNetworkConfig=getMainNetETHConfig();
        }else{
            activeNetworkConfig=getAnvilETHConfig();
        }
    }

    function getSepoliaETHConfig() public pure returns(NetworkConfig memory ){
        NetworkConfig memory sepoliaconfig=NetworkConfig({priceFeed:0x694AA1769357215DE4FAC081bf1f309aDC325306});
        return sepoliaconfig;
    }
    function getMainNetETHConfig() public pure returns(NetworkConfig memory){
        NetworkConfig memory MainnNetconfig=NetworkConfig({priceFeed:0x5f4eC3Df9cbd43714FE2740f5E3616155c5b8419});
        return MainnNetconfig;
    }
    function getAnvilETHConfig() public  returns(NetworkConfig memory){
        if (activeNetworkConfig.priceFeed!=address(0)){
                    return activeNetworkConfig;
        }

        vm.startBroadcast();
        MockV3Aggregator mockpricefeed=new MockV3Aggregator(8,200e8);
        vm.stopBroadcast();


        NetworkConfig memory anvilconfig=NetworkConfig({priceFeed:address(mockpricefeed)});
        return anvilconfig;

    }


}