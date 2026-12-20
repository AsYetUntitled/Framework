#include "\life_server\script_macros.hpp"
/*
    File: fn_pickupAction.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Server-authoritative pickup lock using remoteExecutedOwner and item variable verification.
*/
params [
    ["_obj",objNull,[objNull]],
    ["_client",objNull,[objNull]]
];

if (isNull _obj) exitWith {};
private _targetOwner = if (remoteExecutedOwner > 0) then {remoteExecutedOwner} else {owner _client};
if (_targetOwner <= 0 && {!isServer}) exitWith {};

private _itemData = _obj getVariable ["item",[]];
if (_itemData isEqualTo []) exitWith {};

if !(_obj getVariable ["inUse",false]) then {
    _obj setVariable ["inUse",true,true];
    private _isCash = ((_itemData param [0,""]) isEqualTo "money") || {(typeOf _obj) isEqualTo "Land_Money_F"};
    if (_isCash) then {
        _obj remoteExecCall ["life_fnc_pickupMoney",_targetOwner];
    } else {
        _obj remoteExecCall ["life_fnc_pickupItem",_targetOwner];
    };
};
