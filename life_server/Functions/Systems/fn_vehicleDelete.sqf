#include "\life_server\script_macros.hpp"
/*
    File: fn_vehicleDelete.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Doesn't actually delete since we don't give our DB user that type of
    access so instead we set it to alive=0 so it never shows again.
*/
private ["_vid","_sp","_pid","_query","_type","_thread"];
_vid = [_this,0,-1,[0]] call BIS_fnc_param;
_pid = [_this,1,"",[""]] call BIS_fnc_param;
_sp = [_this,2,2500,[0]] call BIS_fnc_param;
_unit = [_this,3,objNull,[objNull]] call BIS_fnc_param;
_type = [_this,4,"",[""]] call BIS_fnc_param;

if (_vid isEqualTo -1 || _pid isEqualTo "" || _sp isEqualTo 0 || isNull _unit || _type isEqualTo "") exitWith {};

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _pid) || {!(owner _unit isEqualTo remoteExecutedOwner)}}) exitWith {
    diag_log format ["[SECURITY] Rejected TON_fnc_vehicleDelete UID/owner spoof: caller=%1 target=%2 vid=%3",_callerUID,_pid,_vid];
};

_unit = owner _unit;

_query = "UPDATE vehicles SET alive=0 WHERE pid=? AND id=?";

_thread = [_query,1,false,[_pid,_vid]] call DB_fnc_asyncCall;