#include "\life_server\script_macros.hpp"
/*
    File: fn_getID.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Used for the admin menu returns the player ID for in-game bans/kicks.
    https://community.bistudio.com/wiki/Multiplayer_Server_Commands
*/
params [
    ["_target",objNull,[objNull]],
    ["_caller",objNull,[objNull]]
];
if (isNull _target || {isNull _caller}) exitWith {};

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER")) then {
    private _admLvl = serverNamespace getVariable [format ["life_srv_admin_%1",_callerUID],0];
    if (_admLvl < 1 || {!(owner _caller isEqualTo remoteExecutedOwner)}) exitWith {
        diag_log format ["[SECURITY] Rejected TON_fnc_getID unauthorized caller=%1",_callerUID];
    };
    private _id = owner _target;
    [_id] remoteExecCall ["life_fnc_adminID",remoteExecutedOwner];
} else {
    private _id = owner _target;
    private _ret = owner _caller;
    [_id] remoteExecCall ["life_fnc_adminID",_ret];
};
