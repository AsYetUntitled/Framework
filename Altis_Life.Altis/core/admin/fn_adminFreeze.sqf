#include "..\..\script_macros.hpp"
/*
    File: fn_adminFreeze.sqf
    Author: ColinM9991

    Description: Freezes selected player
*/
if (FETCH_CONST(life_adminlevel) < 4) exitWith {closeDialog 0; hint localize "STR_ANOTF_ErrorLevel";};

if ((lbCurSel 2902) isEqualTo -1) exitWith {};
private _unit = objectFromNetId (lbData [2902,lbCurSel 2902]);
if (isNull _unit) exitWith {};
if (_unit isEqualTo player) exitWith {hint localize "STR_ANOTF_Error";};

[player] remoteExec ["life_fnc_freezePlayer",_unit];
