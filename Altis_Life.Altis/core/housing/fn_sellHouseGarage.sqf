#include "..\..\script_macros.hpp"
/*
    File: fn_sellHouseGarage.sqf
    Author: BoGuu
    Description:
    Sell functionality for house garages.
*/

if (dialog) then {closeDialog 0;};
if (life_action_inUse) exitWith {};

private _house = param [0,objNull,[objNull]];
private _uid = getPlayerUID player;

if (isNull _house) exitWith {};
if !(_house getVariable ["garageBought",false]) exitWith {hint localize "STR_Garage_NotOwned";};
if !(((_house getVariable ["house_owner",[""]]) select 0) isEqualTo _uid) exitWith {hint localize "STR_Garage_NotOwner";};
if (_house getVariable ["house_sold",false]) exitWith {};
closeDialog 0;

private _sellPrice = LIFE_SETTINGS(getNumber,"houseGarage_sellPrice");

life_action_inUse = true;
_action = [
    format [localize "STR_House_SellGarageMSG",
    [_sellPrice] call life_fnc_numberText],
    localize "STR_House_GarageSell",
    localize "STR_Global_Sell",
    localize "STR_Global_Cancel"
] call BIS_fnc_guiMessage;

if (_action) then {
    if (!(_house getVariable ["garageBought",false]) || {_house getVariable ["house_sold",false]} || {!(((_house getVariable ["house_owner",[""]]) select 0) isEqualTo _uid)}) exitWith {};

    _house setVariable ["garageBought",false,true];

    if (life_HC_isActive) then {
        [_uid,_house,1] remoteExec ["HC_fnc_houseGarage",HC_Life];
    } else {
        [_uid,_house,1] remoteExec ["TON_fnc_houseGarage",RSERV];
    };

    BANK = BANK + _sellPrice;
    [1] call SOCK_fnc_updatePartial;
};
life_action_inUse = false;
