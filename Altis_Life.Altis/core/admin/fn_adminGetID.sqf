#include "..\..\script_macros.hpp"
/*
    File: fn_adminGetID.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Fetches the selected ID of the player.
    Used by in-game admins to issue bans/kicks.
    https://community.bistudio.com/wiki/Multiplayer_Server_Commands
*/
if (FETCH_CONST(life_adminlevel) < 1) exitWith {closeDialog 0;};
if ((lbCurSel 2902) isEqualTo -1) exitWith {};

private _unit = objectFromNetId (lbData [2902,lbCurSel 2902]);
if (isNull _unit) exitWith {};

[_unit,player] remoteExecCall ["TON_fnc_getID",2];