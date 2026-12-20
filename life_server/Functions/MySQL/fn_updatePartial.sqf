#include "\life_server\script_macros.hpp"
/*
    File: fn_updatePartial.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Takes partial data of a player and updates it, this is meant to be
    less network intensive towards data flowing through it for updates.
*/
private ["_uid","_side","_value","_value1","_value2","_mode","_query"];
_uid = [_this,0,"",[""]] call BIS_fnc_param;
_side = [_this,1,sideUnknown,[civilian]] call BIS_fnc_param;
_mode = [_this,3,-1,[0]] call BIS_fnc_param;

if (_uid isEqualTo "" || _side isEqualTo sideUnknown) exitWith {}; //Bad.

private _callerUID = RPC_CALLER_UID;
if (!(_callerUID isEqualTo "SERVER") && {!(_callerUID isEqualTo _uid)}) exitWith {
    diag_log format ["[SECURITY] Rejected DB_fnc_updatePartial UID spoof: caller=%1 target=%2 mode=%3",_callerUID,_uid,_mode];
};
_query = "";
private _queryParams = [];

switch (_mode) do {
    case 0: {
        _value = [_this,2,0,[0]] call BIS_fnc_param;
        _value = [_value] call DB_fnc_numberSafe;
        _query = "UPDATE players SET cash=? WHERE pid=?";
        _queryParams = [_value,_uid];
    };

    case 1: {
        _value = [_this,2,0,[0]] call BIS_fnc_param;
        _value = [_value] call DB_fnc_numberSafe;
        _query = "UPDATE players SET bankacc=? WHERE pid=?";
        _queryParams = [_value,_uid];
    };

    case 2: {
        _value = [_this,2,[],[[]]] call BIS_fnc_param;
        //Does something license related but I can't remember I only know it's important?
        for "_i" from 0 to count(_value)-1 do {
            _bool = [(_value select _i) select 1] call DB_fnc_bool;
            _value set[_i,[(_value select _i) select 0,_bool]];
        };
        _value = [_value] call DB_fnc_mresArray;
        switch (_side) do {
            case west: {_query = "UPDATE players SET cop_licenses=? WHERE pid=?";};
            case civilian: {_query = "UPDATE players SET civ_licenses=? WHERE pid=?";};
            case independent: {_query = "UPDATE players SET med_licenses=? WHERE pid=?";};
        };
        _queryParams = [_value,_uid];
    };

    case 3: {
        _value = [_this,2,[],[[]]] call BIS_fnc_param;
        _value = [_value] call DB_fnc_mresArray;
        switch (_side) do {
            case west: {_query = "UPDATE players SET cop_gear=? WHERE pid=?";};
            case civilian: {_query = "UPDATE players SET civ_gear=? WHERE pid=?";};
            case independent: {_query = "UPDATE players SET med_gear=? WHERE pid=?";};
        };
        _queryParams = [_value,_uid];
    };

    case 4: {
        _value = [_this,2,false,[true]] call BIS_fnc_param;
        _value = [_value] call DB_fnc_bool;
        _value2 = [_this,4,[],[[]]] call BIS_fnc_param;
        _value2 = if (count _value2 isEqualTo 3) then {_value2} else {[0,0,0]};
        _value2 = [_value2] call DB_fnc_mresArray;
        _query = "UPDATE players SET civ_alive=?, civ_position=? WHERE pid=?";
        _queryParams = [_value,_value2,_uid];
    };

    case 5: {
        _value = [_this,2,false,[true]] call BIS_fnc_param;
        _value = [_value] call DB_fnc_bool;
        _query = "UPDATE players SET arrested=? WHERE pid=?";
        _queryParams = [_value,_uid];
    };

    case 6: {
        _value1 = [_this,2,0,[0]] call BIS_fnc_param;
        _value2 = [_this,4,0,[0]] call BIS_fnc_param;
        _value1 = [_value1] call DB_fnc_numberSafe;
        _value2 = [_value2] call DB_fnc_numberSafe;
        _query = "UPDATE players SET cash=?, bankacc=? WHERE pid=?";
        _queryParams = [_value1,_value2,_uid];
    };

    case 7: {
        _array = [_this,2,[],[[]]] call BIS_fnc_param;
        [_uid,_side,_array,0] call TON_fnc_keyManagement;
    };
};

if (_query isEqualTo "") exitWith {};

[_query,1,false,_queryParams] call DB_fnc_asyncCall;
