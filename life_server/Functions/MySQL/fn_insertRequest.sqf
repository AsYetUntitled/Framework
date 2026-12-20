#include "\life_server\script_macros.hpp"
/*
    File: fn_insertRequest.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Adds a player to the database upon first joining of the server.
    Recieves information from core\sesison\fn_insertPlayerInfo.sqf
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
if ((_uid isEqualTo "") || (_name isEqualTo "")) exitWith {systemChat "Bad UID or name";}; //Let the client be 'lost' in 'transaction'
if (isNull _returnToSender) exitWith {systemChat "ReturnToSender is Null!";}; //No one to send this to!

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid) || {!(owner _returnToSender isEqualTo remoteExecutedOwner)}}) exitWith {
    diag_log format ["[SECURITY] Rejected DB_fnc_insertRequest UID/owner spoof: caller=%1 target=%2",_callerUID,_uid];
};

_query = "SELECT pid, name FROM players WHERE pid=?";


_tickTime = diag_tickTime;
_queryResult = [_query,2,false,[_uid]] call DB_fnc_asyncCall;

if (EXTDB_SETTING(getNumber,"DebugMode") isEqualTo 1) then {
    diag_log "------------- Insert Query Request -------------";
    diag_log format ["QUERY: %1",_query];
    diag_log format ["Time to complete: %1 (in seconds)",(diag_tickTime - _tickTime)];
    diag_log format ["Result: %1",_queryResult];
    diag_log "------------------------------------------------";
};

//Double check to make sure the client isn't in the database...
if (_queryResult isEqualType "") exitWith {[] remoteExecCall ["SOCK_fnc_dataQuery",(owner _returnToSender)];}; //There was an entry!
if !(count _queryResult isEqualTo 0) exitWith {[] remoteExecCall ["SOCK_fnc_dataQuery",(owner _returnToSender)];};

//Compute authoritative starting funds on server
_money = 0;
_bank = switch (side _returnToSender) do {
    case west: {LIFE_SETTINGS(getNumber,"bank_cop")};
    case independent: {LIFE_SETTINGS(getNumber,"bank_med")};
    default {LIFE_SETTINGS(getNumber,"bank_civ")};
};

//Clense and prepare some information.
_name = [_name] call DB_fnc_mresString; //Clense the name of bad chars.
_alias = [[_name]] call DB_fnc_mresArray;
_money = [_money] call DB_fnc_numberSafe;
_bank = [_bank] call DB_fnc_numberSafe;

//Prepare the query statement..
_query = "INSERT INTO players (pid, name, cash, bankacc, aliases, cop_licenses, med_licenses, civ_licenses, civ_gear, cop_gear, med_gear) VALUES(?, ?, ?, ?, ?, '""[]""', '""[]""', '""[]""', '""[]""', '""[]""', '""[]""')";

[_query,1,false,[_uid,_name,_money,_bank,_alias]] call DB_fnc_asyncCall;
[] remoteExecCall ["SOCK_fnc_dataQuery",(owner _returnToSender)];
