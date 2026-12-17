/*
    File: fn_spawnConfirm.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Spawns the player where he selected.
*/
private ["_spCfg","_sp","_spawnPos"];
closeDialog 0;
cutText ["","BLACK IN"];
if (life_spawn_point isEqualTo []) then {
    private ["_sp","_spCfg"];
    _spCfg = [playerSide] call life_fnc_spawnPointCfg;
    _sp = _spCfg select 0;

    if (playerSide isEqualTo civilian) then {
        private _spBuildingList = missionNamespace getVariable [_sp select 0, []];
        if !(_spBuildingList isEqualType [] && {!(_spBuildingList isEqualTo [])}) then {
            player setPos (getMarkerPos (_sp select 0));
        } else {
            _spawnPos = selectRandom _spBuildingList;
            _spawnPos = _spawnPos buildingPos 0;
            player setPos _spawnPos;
        };
    } else {
        player setPos (getMarkerPos (_sp select 0));
    };
    titleText[format ["%2 %1",_sp select 1,localize "STR_Spawn_Spawned"],"BLACK IN"];
} else {
    if (playerSide isEqualTo civilian) then {
        private _spBuildingList = missionNamespace getVariable [life_spawn_point select 0, []];
        if !(_spBuildingList isEqualType [] && {!(_spBuildingList isEqualTo [])}) then {

            if (((life_spawn_point select 0) find "house") != -1) then {
                private ["_bPos","_houses","_house","_pos"];
                _houses = nearestObjects [getMarkerPos (life_spawn_point select 0),["House_F"],10];
                if (_houses isEqualTo []) exitWith {
                    player setPos (getMarkerPos (life_spawn_point select 0));
                };
                _house = _houses select 0;
                _bPos = [_house] call life_fnc_getBuildingPositions;

                if (_bPos isEqualTo []) exitWith {
                    player setPos (getMarkerPos (life_spawn_point select 0));
                };

                {_bPos = _bPos - [(_house buildingPos _x)];} forEach (_house getVariable ["slots",[]]);
                if (_bPos isEqualTo []) exitWith {
                    player setPos (getMarkerPos (life_spawn_point select 0));
                };
                _pos = selectRandom _bPos;
                player setPosATL _pos;
            } else {
                player setPos (getMarkerPos (life_spawn_point select 0));
            };
        } else {
            _spawnPos = selectRandom _spBuildingList;
            _spawnPos = _spawnPos buildingPos 0;
            player setPos _spawnPos;
        };
    } else {
        player setPos (getMarkerPos (life_spawn_point select 0));
    };
    titleText[format ["%2 %1",life_spawn_point select 1,localize "STR_Spawn_Spawned"],"BLACK IN"];
};

if (life_firstSpawn) then {
    life_firstSpawn = false;
    [] call life_fnc_welcomeNotification;
};
[] call life_fnc_playerSkins;
[] call life_fnc_hudSetup;
