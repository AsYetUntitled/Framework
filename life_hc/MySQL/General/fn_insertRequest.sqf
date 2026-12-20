#include "\life_hc\hc_macros.hpp"
/*
    File: fn_insertRequest.sqf
    Author: Bryan "Tonic" Boardwine

    This file is for Nanou's HeadlessClient.

    Description:
    Does something with inserting... Don't have time for
    descriptions... Need to write it...
*/
private ["_queryResult","_query","_alias"];
params [
    "_uid",
    "_name",
    ["_money",-1,[0]],
    ["_bank",-1,[0]],
    ["_returnToSender",objNull,[objNull]]
];

//Error checks
if ((_uid isEqualTo "") || (_name isEqualTo "")) exitWith {};
if (isNull _returnToSender) exitWith {};

_query = "SELECT pid, name FROM players WHERE pid=?";

_tickTime = diag_tickTime;
_queryResult = [_query,2,false,[_uid]] call HC_fnc_asyncCall;

//Double check to make sure the client isn't in the database...
if (_queryResult isEqualType "") exitWith {[] remoteExecCall ["SOCK_fnc_dataQuery",_returnToSender];}; //There was an entry!
if !(count _queryResult isEqualTo 0) exitWith {[] remoteExecCall ["SOCK_fnc_dataQuery",_returnToSender];};

//Compute authoritative starting funds
_money = 0;
_bank = switch (side _returnToSender) do {
    case west: {LIFE_SETTINGS(getNumber,"bank_cop")};
    case independent: {LIFE_SETTINGS(getNumber,"bank_med")};
    default {LIFE_SETTINGS(getNumber,"bank_civ")};
};

//Clense and prepare some information.
_name = [_name] call HC_fnc_mresString; //Clense the name of bad chars.
_alias = [[_name]] call HC_fnc_mresArray;
_money = [_money] call HC_fnc_numberSafe;
_bank = [_bank] call HC_fnc_numberSafe;

//Prepare the query statement..
_query = "INSERT INTO players (pid, name, cash, bankacc, aliases, cop_licenses, med_licenses, civ_licenses, civ_gear, cop_gear, med_gear) VALUES(?, ?, ?, ?, ?, '""[]""', '""[]""', '""[]""', '""[]""', '""[]""', '""[]""')";

[_query,1,false,[_uid,_name,_money,_bank,_alias]] call HC_fnc_asyncCall;
[] remoteExecCall ["SOCK_fnc_dataQuery",_returnToSender];
