/*
    File: fn_houseCleanup.sqf
    Author: NiiRoZz

    Description:
    Saves and cleans up storage containers owned by a disconnecting player
    to prevent container dupes and lingering null references on houses.
*/
params [
    ["_uid","",[""]]
];

if (_uid isEqualTo "") exitWith {};

private _query = "SELECT pos FROM containers WHERE pid=? AND owned=1";
private _containers = [_query,2,true,[_uid]] call DB_fnc_asyncCall;

{
    _x params ["_pos"];
    _pos = parseSimpleArray _pos;
    if (_pos isEqualTo []) then {continue};

    {
        private _ownerArr = _x getVariable ["container_owner",[]];
        if ((_ownerArr param [0,""]) isEqualTo _uid) then {
            _x setVariable ["trunk_in_use",true,true];
            _x setVariable ["trunk_in_use_by",objNull,true];

            private _containerID = _x getVariable ["container_id",-1];
            if !(_containerID isEqualTo -1) then {
                private _trunkData = [_x getVariable ["Trunk",[[],0]]] call DB_fnc_mresArray;
                private _vehItems = getItemCargo _x;
                private _vehMags = getMagazineCargo _x;
                private _vehWeapons = getWeaponCargo _x;
                private _vehBackpacks = getBackpackCargo _x;
                private _cargo = [_vehItems,_vehMags,_vehWeapons,_vehBackpacks];
                if ((count (_vehItems select 0) isEqualTo 0) && {count (_vehMags select 0) isEqualTo 0} && {count (_vehWeapons select 0) isEqualTo 0} && {count (_vehBackpacks select 0) isEqualTo 0}) then {
                    _cargo = [];
                };
                _cargo = [_cargo] call DB_fnc_mresArray;

                ["UPDATE containers SET inventory=?, gear=? WHERE id=?",1,false,[_trunkData,_cargo,_containerID]] call DB_fnc_asyncCall;
            };

            clearItemCargoGlobal _x;
            clearMagazineCargoGlobal _x;
            clearWeaponCargoGlobal _x;
            clearBackpackCargoGlobal _x;
            deleteVehicle _x;
        };
    } forEach (nearestObjects [_pos,["Box_IND_Grenades_F","B_supplyCrate_F"],12]);

    private _house = nearestObject [_pos, "House"];
    if (!isNull _house) then {
        private _remaining = (_house getVariable ["containers",[]]) select {!isNull _x};
        if (_remaining isEqualTo []) then {
            _house setVariable ["containers",nil,true];
        } else {
            _house setVariable ["containers",_remaining,true];
        };
    };
} forEach _containers;
