//SPDX-License-Identifier: MIT
pragma solidity ^0.8.18;

import {Test, console} from "forge-std/Test.sol";
import {FundMe} from "../../src/FundMe.sol";
import {DeployFundMe} from "../../script/DeployFundMe.s.sol";

contract FundMeTest is Test {
    FundMe fundMe;

    address USER = makeAddr("user");
    uint256 constant SEND_VALUE = 0.01 ether;
    uint256 constant STARTING_BALANCE = 10 ether;
    uint256 constant GAS_PRICE = 1;

    function setUp() external {
        // FundMe fundMe = new FundMe(0x694AA1769357215DE4FAC081bf1f309aDC325306);
        DeployFundMe deployFundMe = new DeployFundMe();
        fundMe = deployFundMe.run();
        vm.deal(USER, STARTING_BALANCE);
    }

    function testMinimunDollarIsFive() public view {
        assertEq(fundMe.MINIMUM_USD(), 5e18);
    }

    function testOwnerIsMsgSender() public view {
        assertEq(fundMe.getOwner(), msg.sender);
    }

    function testPriceFeedVersionIsAccurate() public view {
        uint256 version = fundMe.getVersion();
        assertEq(version, 4);
    }

    function testFundFailsWithoutEnoughEth() public {
        vm.expectRevert();
        fundMe.fund();
    }
    function testFundUpdatesFundedDataStructure() public {
        vm.prank(USER); // next tx will be sent by USER
        fundMe.fund{value: SEND_VALUE}();
        uint256 amountFunded = fundMe.getAddressToAmountFunded(USER);
        assertEq(amountFunded, SEND_VALUE);
    }

    function testAddFunderToArrayOfFunders() public  {
        vm.prank(USER);// next tx will be sent by USER
        fundMe.fund{value: SEND_VALUE}();// we just have one funder, so index will be 0
        address funder = fundMe.getFunder(0); // we just have one funder at index 0
        assertEq(funder, USER);// we just have one funder, so index will be 0
    }

    modifier funded() {
        vm.prank(USER); // next tx will be sent by USER
        fundMe.fund{value: SEND_VALUE}(); // fund the contract with some value so that we can test the withdraw function
        _;
    }

    function testOnlyOwnerCanWithdraw() public funded {
        //what is this expect revert doing? explain in simple terms
        // we expect the withdraw function to revert when called by a non-owner, which is USER in this case, because only the owner of the contract should be able to withdraw the funds

        vm.prank(USER); // next tx will be sent by USER, which is not the owner of the contract
        vm.expectRevert();// we expect the withdraw function to revert when called by a non-owner
        fundMe.withdraw(); // we expect the withdraw function to revert when called by a non-owner
    }
    
    function testWithdrawWithASingleFunder() public funded {
        // arrange - get the starting balance of the owner and the contract
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // get the starting balance of the owner
        uint256 startingFundMeBalance = address(fundMe).balance; // get the starting balance of the contract

        // act - withdraw the funds from the contract
        
        vm.prank(fundMe.getOwner()); // next tx will be sent by the owner of the contract
        fundMe.withdraw(); // withdraw the funds from the contract
        

        // assert - get the ending balance of the owner and the contract
        uint256 endingOwnerBalance = fundMe.getOwner().balance; // get the ending balance of the owner
        uint256 endingFundMeBalance = address(fundMe).balance; // get the ending balance of the contract

        assertEq(endingFundMeBalance, 0); // we expect the ending balance of the contract to be 0 after withdrawal
        assertEq(startingOwnerBalance + startingFundMeBalance, endingOwnerBalance); // we expect the ending balance of the owner to be equal to the starting balance of the owner plus the starting balance of the contract
    }

    function testWithdrawFromMultipleFunders() public funded {
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank new address
            // vm.deal new address with some ether
            // address()
            hoax(address(i), SEND_VALUE); 
            fundMe.fund{value: SEND_VALUE}();

        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // get the starting balance of the contract after multiple funders have funded the contract
        uint256 startingFundMeBalance = address(fundMe).balance; // get the starting balance of the contract after multiple funders have funded the contract
        vm.startPrank(fundMe.getOwner()); // next tx will be sent by the owner of the contract
        fundMe.withdraw(); // withdraw the funds from the contract
        vm.stopPrank(); // stop sending txs as the owner of the contract

        // assert - get the ending balance of the owner and the contract
        assert(address(fundMe).balance == 0); // we expect the ending balance of the contract to be 0 after withdrawal
        assert(startingOwnerBalance + startingFundMeBalance == fundMe.getOwner().balance); // we expect the ending balance of the owner to be equal to the starting balance of the owner plus the starting balance of the contract
    
    }

    function testWithdrawFromMultipleFundersCheaper() public funded {
        uint160 numberOfFunders = 10;
        uint160 startingFunderIndex = 1;
        
        for (uint160 i = startingFunderIndex; i < numberOfFunders; i++) {
            // vm.prank new address
            // vm.deal new address with some ether
            // address()
            hoax(address(i), SEND_VALUE); 
            fundMe.fund{value: SEND_VALUE}();

        }
        uint256 startingOwnerBalance = fundMe.getOwner().balance; // get the starting balance of the contract after multiple funders have funded the contract
        uint256 startingFundMeBalance = address(fundMe).balance; // get the starting balance of the contract after multiple funders have funded the contract
        vm.startPrank(fundMe.getOwner()); // next tx will be sent by the owner of the contract
        fundMe.cheaperWithdraw(); // withdraw the funds from the contract
        vm.stopPrank(); // stop sending txs as the owner of the contract

        // assert - get the ending balance of the owner and the contract
        assert(address(fundMe).balance == 0); // we expect the ending balance of the contract to be 0 after withdrawal
        assert(startingOwnerBalance + startingFundMeBalance == fundMe.getOwner().balance); // we expect the ending balance of the owner to be equal to the starting balance of the owner plus the starting balance of the contract
    
    }
}
