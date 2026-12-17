#include "..\..\script_macros.hpp"
/*
    File: fn_jerryRefuel.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Refuels the vehicle if the player has a fuel can (only consumes the item upon completion).
*/
private _vehicle = cursorObject;
life_interrupted = false;

if (life_action_inUse) exitWith {};
if (isNull _vehicle) exitWith {hint localize "STR_ISTR_Jerry_NotLooking";};
if (!(_vehicle isKindOf "LandVehicle") && {!(_vehicle isKindOf "Air")} && {!(_vehicle isKindOf "Ship")}) exitWith {};
if (player distance _vehicle > 7.5) exitWith {hint localize "STR_ISTR_Jerry_NotNear";};
if (life_inv_fuelFull < 1) exitWith {};

life_action_inUse = true;

private _displayName = FETCH_CONFIG2(getText,"CfgVehicles",(typeOf _vehicle),"displayName");
private _upp = format [localize "STR_ISTR_Jerry_Process",_displayName];

disableSerialization;
"progressBar" cutRsc ["life_progress","PLAIN"];
private _ui = uiNamespace getVariable "life_progress";
private _progress = _ui displayCtrl 38201;
private _pgText = _ui displayCtrl 38202;
_pgText ctrlSetText format ["%2 (1%1)...","%",_upp];
_progress progressSetPosition 0.01;
private _cP = 0.01;
private _badDistance = false;

for "_i" from 0 to 1 step 0 do {
    if (animationState player != "AinvPknlMstpSnonWnonDnon_medic_1") then {
        [player,"AinvPknlMstpSnonWnonDnon_medic_1",true] remoteExecCall ["life_fnc_animSync",RCLIENT];
        player switchMove "AinvPknlMstpSnonWnonDnon_medic_1";
        player playMoveNow "AinvPknlMstpSnonWnonDnon_medic_1";
    };
    uiSleep 0.2;
    if (isNull _ui) then {
        "progressBar" cutRsc ["life_progress","PLAIN"];
        _ui = uiNamespace getVariable "life_progress";
        _progress = _ui displayCtrl 38201;
        _pgText = _ui displayCtrl 38202;
    };
    _cP = _cP + 0.01;
    _progress progressSetPosition _cP;
    _pgText ctrlSetText format ["%3 (%1%2)...",round(_cP * 100),"%",_upp];
    if (_cP >= 1) exitWith {};
    if (!alive player || {life_istazed} || {life_isknocked} || {player getVariable ["restrained",false]} || {isNull _vehicle} || {!alive _vehicle}) exitWith {};
    if (player distance _vehicle > 7.5) exitWith {_badDistance = true;};
    if (life_interrupted) exitWith {};
};

life_action_inUse = false;
"progressBar" cutText ["","PLAIN"];
player playActionNow "stop";

if (!alive player || {life_istazed} || {life_isknocked} || {player getVariable ["restrained",false]} || {isNull _vehicle} || {!alive _vehicle}) exitWith {};
if (_badDistance) exitWith {titleText [localize "STR_ISTR_Jerry_NotNear","PLAIN"];};
if (life_interrupted) exitWith {life_interrupted = false; titleText [localize "STR_NOTF_ActionCancel","PLAIN"];};
if !([false,"fuelFull",1] call life_fnc_handleInv) exitWith {};

private _fuelAmount = call {
    if (_vehicle isKindOf "LandVehicle") exitWith {0.5};
    if (_vehicle isKindOf "Air") exitWith {0.2};
    0.35;
};
private _newFuel = ((fuel _vehicle) + _fuelAmount) min 1;

if (local _vehicle) then {
    _vehicle setFuel _newFuel;
} else {
    [_vehicle,_newFuel] remoteExecCall ["life_fnc_setFuel",_vehicle];
};

titleText [format [localize "STR_ISTR_Jerry_Success",_displayName],"PLAIN"];
[true,"fuelEmpty",1] call life_fnc_handleInv;
