#include "..\..\script_macros.hpp"
/*
    File: fn_placestorage.sqf
    Author: NiiRoZz

    Description:
    Replaces the local preview container with a placed networked storage crate.
*/
if (!life_container_active) exitWith {};
if (isNull life_container_activeObj) exitWith {};
private _className = typeOf life_container_activeObj;
if !(_className in ["B_supplyCrate_F","Box_IND_Grenades_F"]) exitWith {};

private _preview = life_container_activeObj;
private _isFloating = ((getPos _preview) select 2) >= 0.1;
private _posATL = getPosATL _preview;
private _vecDir = vectorDir _preview;
private _vecUp = vectorUp _preview;

detach _preview;
deleteVehicle _preview;

life_container_active = false;
life_container_activeObj = objNull;

private _itemName = ["storagesmall","storagebig"] select (_className isEqualTo "B_supplyCrate_F");
if !([false,_itemName,1] call life_fnc_handleInv) exitWith {};

private _container = createVehicle [_className, [0,0,999], [], 0, "NONE"];
_container allowDamage false;
_container enableRopeAttach false;
clearWeaponCargoGlobal _container;
clearMagazineCargoGlobal _container;
clearItemCargoGlobal _container;
clearBackpackCargoGlobal _container;

_container setPosATL [_posATL select 0, _posATL select 1, (_posATL select 2) + 0.7];
_container setVectorDirAndUp [_vecDir, _vecUp];

[_container, _isFloating] call life_fnc_placeContainer;
