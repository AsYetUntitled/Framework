/*
    File: fn_jumpFnc.sqf
    Author: Bryan "Tonic" Boardwine

    Description:
    Makes the target jump safely while capping horizontal speed against mouse-whip velocity exploits.
*/
private _unit = param [0,objNull,[objNull]];
if (isNull _unit || {!alive _unit}) exitWith {};
if ((animationState _unit) isEqualTo "AovrPercMrunSrasWrflDf") exitWith {};

private _oldpos = getPosATL _unit;

if (local _unit) then {
    private _v1 = 3.82;
    private _v2 = 0.4;
    private _dir = getDir _unit;
    private _vel = velocity _unit;
    private _vx = (_vel select 0) + (sin _dir * _v2);
    private _vy = (_vel select 1) + (cos _dir * _v2);
    private _horizSpeed = sqrt ((_vx * _vx) + (_vy * _vy));
    if (_horizSpeed > 6.5) then {
        private _scale = 6.5 / _horizSpeed;
        _vx = _vx * _scale;
        _vy = _vy * _scale;
    };
    _unit setVelocity [_vx, _vy, ((_vel select 2) + _v1) min 4.5];
};

private _anim = animationState _unit;
_unit switchMove "AovrPercMrunSrasWrflDf";

if (local _unit) then {
    waitUntil {
        if (((getPos _unit) select 2) > 4) then {
            _unit setPosATL _oldpos;
            _unit setVelocity [0, 0, 0];
        } else {
            private _curVel = velocity _unit;
            private _curHoriz = sqrt (((_curVel select 0) ^ 2) + ((_curVel select 1) ^ 2));
            if (_curHoriz > 7.5) then {
                private _clamp = 6.5 / _curHoriz;
                _unit setVelocity [(_curVel select 0) * _clamp, (_curVel select 1) * _clamp, (_curVel select 2) min 4.5];
            };
        };
        (animationState _unit) != "AovrPercMrunSrasWrflDf" || {!alive _unit}
    };
    if (alive _unit) then {
        _unit switchMove _anim;
    };
};
