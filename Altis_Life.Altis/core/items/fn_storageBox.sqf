#include "..\..\script_macros.hpp"
/*
    File: fn_storageBox.sqf
    Author: NiiRoZz

    Description:
    Creates a non-colliding local preview storage crate attached to the player.
*/
params [
    ["_size",false,[false]]
];

if (life_container_active) exitWith {};
if (!(nearestObject [player, "House"] in life_vehicles)) exitWith {hint localize "STR_ISTR_Box_NotinHouse";};

life_container_active = true;
closeDialog 0;

private _className = ["Box_IND_Grenades_F","B_supplyCrate_F"] select _size;
private _object = _className createVehicleLocal [0,0,0];

_object enableSimulation false;
_object allowDamage false;
_object disableCollisionWith player;
{_object disableCollisionWith _x;} forEach (nearestObjects [player, ["Man","LandVehicle","Air","Ship"], 50]);

life_container_activeObj = _object;
private _attachPos = [0.16, 3, ((boundingBoxReal _object) select 1) select 2];
_object attachTo [player, _attachPos];

clearWeaponCargoGlobal _object;
clearMagazineCargoGlobal _object;
clearItemCargoGlobal _object;
clearBackpackCargoGlobal _object;

titleText [localize "STR_NOTF_PlaceContainer", "PLAIN"];
