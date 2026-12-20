#include "..\..\script_macros.hpp"
/*
    File: fn_weaponShopSelection.sqf
    Author: Bryan "Tonic" Boardwine
    Edited: mohsen98

    Description:
    Checks the weapon & adds the price tag.
*/
private ["_control","_index","_shop","_priceTag","_price","_item","_itemArray","_bool"];
_control = [_this,0,controlNull,[controlNull]] call BIS_fnc_param;
_index = [_this,1,-1,[0]] call BIS_fnc_param;
_shop = uiNamespace getVariable ["Weapon_Shop",""];
if (isNull _control) exitWith {closeDialog 0;}; //Bad data
if (_index isEqualTo -1) exitWith {}; //Nothing selected

_priceTag = CONTROL(38400,38404);

if ((uiNamespace getVariable ["Weapon_Shop_Filter",0]) isEqualTo 1) then {
    _item = CONTROL_DATAI(_control,_index);
    _itemArray = +(M_CONFIG(getArray,"WeaponShops",_shop,"items"));
    _itemArray append M_CONFIG(getArray,"WeaponShops",_shop,"mags");
    _itemArray append M_CONFIG(getArray,"WeaponShops",_shop,"accs");
    _item = [_item,_itemArray] call TON_fnc_index;
    _price = if (_item isEqualTo -1) then {0} else {((_itemArray select _item) select 3) max 0};
    _priceTag ctrlSetStructuredText parseText format ["<t size='0.8'>Price: <t color='#8cff9b'>$%1</t></t>",[(_price)] call life_fnc_numberText];
    _control lbSetValue[_index,_price];
    uiNamespace setVariable ["Weapon_Shop_SelectedPrice",_price];
} else {
    private _prices = uiNamespace getVariable ["Weapon_Shop_Prices",[]];
    _price = if (_index >= 0 && {_index < count _prices}) then {_prices select _index} else {(_control lbValue _index) max 0};
    uiNamespace setVariable ["Weapon_Shop_SelectedPrice",_price];
    _item = CONTROL_DATAI(_control,_index);
    if (_price > CASH) then {
        _priceTag ctrlSetStructuredText parseText format ["<t size='0.8'>Price: <t color='#ff0000'>$%1</t><br/>You lack: <t color='#8cff9b'>$%2</t></t>",[(_price)] call life_fnc_numberText,[(_price - CASH)] call life_fnc_numberText];
    } else {
        _priceTag ctrlSetStructuredText parseText format ["<t size='0.8'>Price: <t color='#8cff9b'>$%1</t></t>",[(_price)] call life_fnc_numberText];
    };
    if ((uiNamespace getVariable ["Weapon_Magazine",0]) isEqualTo 0 && {(uiNamespace getVariable ["Weapon_Accessories",0]) isEqualTo 0}) then {
        if (isClass (configFile >> "CfgWeapons" >> _item)) then {
            //Magazines menu (supports CfgMagazineWells & all muzzles via compatibleMagazines)
            _itemArray = compatibleMagazines _item;
            _bool = false;
            if !(_itemArray isEqualTo []) then {
                private _compatLower = _itemArray apply {toLower _x};
                {
                    if ((toLower (_x select 0)) in _compatLower) exitWith {_bool = true;};
                } forEach M_CONFIG(getArray,"WeaponShops",_shop,"mags");
            };
            ((findDisplay 38400) displayCtrl 38406) ctrlEnable _bool;

            //Accessories menu (native compatibleItems)
            _itemArray = compatibleItems _item;
            _bool = false;
            if !(_itemArray isEqualTo []) then {
                private _compatAccLower = _itemArray apply {toLower _x};
                {
                    if ((toLower (_x select 0)) in _compatAccLower) exitWith {_bool = true;};
                } forEach M_CONFIG(getArray,"WeaponShops",_shop,"accs");
            };
            ((findDisplay 38400) displayCtrl 38407) ctrlEnable _bool;
        } else {
            ((findDisplay 38400) displayCtrl 38406) ctrlEnable false;
            ((findDisplay 38400) displayCtrl 38407) ctrlEnable false;
        };
    };
};
