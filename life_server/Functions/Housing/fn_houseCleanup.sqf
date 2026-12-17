/*
    File: fn_houseCleanup.sqf
    Author: NiiRoZz

    Description:
    Cleans up containers inside in house of player.
*/
params [
    ["_uid","",[""]]
];

private _query = "SELECT pos FROM containers WHERE pid=? AND owned=1";
private _containers = [_query,2,true,[_uid]] call DB_fnc_asyncCall;

{
    _x params ["_pos"];
    _pos = parseSimpleArray _pos;
    {
        deleteVehicle _x;
    } forEach (nearestObjects[_pos,["Box_IND_Grenades_F","B_supplyCrate_F"],12]);
} forEach _containers;