// SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test,console} from "forge-std/Test.sol";
import {FundMe} from "../src/FundMe.sol";
import {DeployFundMe} from "../script/DeployFundMe.s.sol";
contract FundMeTest is Test{
    FundMe fundMe;
    uint256 constant STARTING_BALANCE = 10 ether;
    address alice = makeAddr("alice");
    
    function setUp() external {
        DeployFundMe c=new DeployFundMe();
        fundMe=c.run();

    }

    function testMinimumUSDFive() public view{
        assertEq(fundMe.MINIMUM_USD(),5e18);
}   

    function testConversionrate() public view{
        uint256 version= fundMe.getVersion();
        console.log(version);
        assertEq(version,4);

    }
    function testFundFailsWIthoutEnoughETH() public  {
    vm.expectRevert(); // <- The next line after this one should revert! If not test fails.
    fundMe.fund();     // <- We send 10 value
}
modifier fundalice(){
    vm.prank(alice);
    vm.deal(alice, STARTING_BALANCE);
        fundMe.fund{value: 10 ether}();
        _;
}

    function testFundUpdatesFundDataStructure() public fundalice {

    fundMe.fund{value: 10 ether}();
    uint256 amountFunded = fundMe.getAddressToAmountFunded(alice);
    assertEq(amountFunded, 10 ether);
}

function testOnlyOwnerCanWithdraw() public fundalice{

        vm.expectRevert();    
        fundMe.withdraw();

    
}
function testWithdrawfromFunder()public fundalice(){
    uint256 startingfundmebal=address(fundMe).balance;
    uint256 startingownerbalance=fundMe.getOwner().balance;

    vm.startPrank(fundMe.getOwner());
    fundMe.withdraw();  
    vm.stopPrank();

    uint256 endingfundmebal=address(fundMe).balance;
    uint256 endingownerbalance=fundMe.getOwner().balance;

    assertEq(endingfundmebal, 0);
    assertEq(startingfundmebal+startingownerbalance, endingownerbalance);

}
    function testwithdrawfrommultipleusers() public {
        uint160 numberofFunders=10;
        uint160 starting=1;

        for(uint160 i=starting;i<=numberofFunders;i++){
            hoax(address(i), STARTING_BALANCE);
            fundMe.fund{value: STARTING_BALANCE}();
            
        }

    uint256 startingfundmebal=address(fundMe).balance;
    uint256 startingownerbalance=fundMe.getOwner().balance;

    vm.startPrank(fundMe.getOwner());
    fundMe.withdraw();  
    vm.stopPrank();



    assertEq(address(fundMe).balance, 0);
    assertEq(startingfundmebal + startingownerbalance , fundMe.getOwner().balance);
    assertEq((numberofFunders) * STARTING_BALANCE ,fundMe.getOwner().balance - startingownerbalance);


    }
}