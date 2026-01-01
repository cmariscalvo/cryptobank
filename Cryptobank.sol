// SPDX-License-Identifier: MIT

pragma solidity 0.8.31;

event EtherSent(address from, uint256 amount);
event EtherWithdrawn(address from, uint256 amount);

contract CryptoBank{

    uint256 immutable MAX_BALANCE;
    address admin;
    mapping(address=>uint256) balances;
    

    error NotEnoughBalance(address client, uint256 actualBalance);
    error MaxBalanceReached(uint256 requiredMaxBalance, uint256 maxBalance);
    error WithdrawError();
    error NotAuthorized(address sender);

    modifier onlyAdminOrClient(){
        if (msg.sender != admin && balances[msg.sender] == 0) revert NotAuthorized(msg.sender);
        _;
    }
    constructor(uint256 _max_balance){
        MAX_BALANCE = _max_balance;
        admin = msg.sender;
    }

    function sendEther() external payable{
        // Using msg.sender we avoid anyone can send ether in the name of another person
        if(balances[msg.sender] + msg.value > MAX_BALANCE) revert MaxBalanceReached(balances[msg.sender] + msg.value, MAX_BALANCE);
        balances[msg.sender] += msg.value;
        emit EtherSent(msg.sender,msg.value);
    }
    function withdrawEther(uint256 amount) external{
        // CEI pattern (checks, effects, interactions)
        if(amount > balances[msg.sender]) revert NotEnoughBalance(msg.sender, balances[msg.sender]);
        balances[msg.sender]-=amount;
        // Aquí tenemos 3 formas de hacerlo: transfer, send, call
        //payable(msg.sender).transfer(amount);
        //payable(msg.sender).send(amount);
        (bool success,) = msg.sender.call{value: amount}("");
        if (success) emit EtherWithdrawn(msg.sender, amount); else revert WithdrawError();
    }
    function getBalance(address client) onlyAdminOrClient external view returns(uint256){
        return balances[client];       
    }
    function getMaxBalance() onlyAdminOrClient external view returns(uint256){
        return MAX_BALANCE;
    }
    function getAdmin() external view returns(address){
        return admin;
    }

}
