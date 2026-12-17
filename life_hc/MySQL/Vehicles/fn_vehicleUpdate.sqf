#include "\life_hc\hc_macros.hpp"
/*
    File: fn_vehicleUpdate.sqf
    Author : NiiRoZz

    This file is for Nanou's HeadlessClient.

    Description:
    Tells the database that this vehicle need update inventory.
*/
private ["_vehicle","_plate","_uid","_query","_sql","_dbInfo","_thread","_cargo","_trunk","_resourceItems","_itemList","_totalweight","_weight"];
_vehicle = [_this,0,objNull,[objNull]] call BIS_fnc_param;
_mode = [_this,1,1,[0]] call BIS_fnc_param;
if (isNull _vehicle) exitWith {}; //NULL

_dbInfo = _vehicle getVariable ["dbInfo",[]];
if (_dbInfo isEqualTo []) exitWith {};
_uid = _dbInfo select 0;
_plate = _dbInfo select 1;
private _vid = _dbInfo param [2,-1];
switch (_mode) do {
    case 1: {
        _vehItems = getItemCargo _vehicle;
        _vehMags = getMagazineCargo _vehicle;
        _vehWeapons = getWeaponCargo _vehicle;
        _vehBackpacks = getBackpackCargo _vehicle;
        _cargo = [_vehItems,_vehMags,_vehWeapons,_vehBackpacks];

        // Keep it clean!
        if (((_vehItems select 0) isEqualTo []) && ((_vehMags select 0) isEqualTo []) && ((_vehWeapons select 0) isEqualTo []) && ((_vehBackpacks select 0) isEqualTo [])) then {_cargo = [];};

        _cargo = [_cargo] call HC_fnc_mresArray;

        if !(_vid isEqualTo -1) then {
            _query = "UPDATE vehicles SET gear=? WHERE id=? AND pid=?";
            _thread = [_query,1,false,[_cargo,_vid,_uid]] call HC_fnc_asyncCall;
        } else {
            _query = "UPDATE vehicles SET gear=? WHERE pid=? AND plate=?";
            _thread = [_query,1,false,[_cargo,_uid,_plate]] call HC_fnc_asyncCall;
        };
    };

    case 2: {
        _resourceItems = LIFE_SETTINGS(getArray,"save_vehicle_items");
        _trunk = _vehicle getVariable ["Trunk",[[],0]];
        _totalweight = 0;
        _items = [];
        {
            if ((_x select 0) in _resourceItems) then {
                _items pushBack [(_x select 0),(_x select 1)];
                _weight = (ITEM_WEIGHT(_x select 0)) * (_x select 1);
                _totalweight = _weight + _totalweight;
            };
        }forEach (_trunk select 0);
        _trunk = [_items,_totalweight];
        _trunk = [_trunk] call HC_fnc_mresArray;

        if !(_vid isEqualTo -1) then {
            _query = "UPDATE vehicles SET inventory=? WHERE id=? AND pid=?";
            _thread = [_query,1,false,[_trunk,_vid,_uid]] call HC_fnc_asyncCall;
        } else {
            _query = "UPDATE vehicles SET inventory=? WHERE pid=? AND plate=?";
            _thread = [_query,1,false,[_trunk,_uid,_plate]] call HC_fnc_asyncCall;
        };
    };
};
