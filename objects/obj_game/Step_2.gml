/// End Step: the cameras. During play each snake has its own camera (with two snakes, the
/// window splits into a top and a bottom view); otherwise one camera pans along the level.
/// The parallax layers are placed per view by the sky layer's begin script.

var _playing = (state == "play" || state == "paused" || state == "clear") && array_length(pl) > 0;

// Creatures parried by a snake's tail shield are knocked back: here, after their own moves.
if (state == "play") with (obj_enemy) if (knock_t > 0) parry_knock_step();
set_split(_playing && array_length(pl) == 2 && net_mode == "");

if (_playing)
{
    var _vw = split_on ? SPLIT_VIEW_W : 640;
    var _vh = split_on ? SPLIT_VIEW_H : 360;
    // A boss up high (the bombard on its ship): one full view zooms out a little, so the deck
    // and the shore below both fit.
    // With the window split, each half zooms out instead (to 1:1), so both halves show the
    // deck and the shore: each snake can see the other.
    // (A boss up high with cam_lock_y keeps the view up there; with cam_zoom, it zooms out too.)
    var _boss_lock = instance_exists(boss) && boss.active && variable_instance_exists(boss, "cam_lock_y");
    var _wide = _boss_lock && variable_instance_exists(boss, "cam_zoom") && boss.cam_zoom;
    // A boss whose lock is made for a full 360-high view (the dragon over his canyon): with the
    // window split, each half zooms out to that height too, so the floor and the boss both fit.
    var _split_zoom = split_on && _boss_lock && variable_instance_exists(boss, "split_zoom") && boss.split_zoom;
    if (_wide && !split_on) { _vw = 800; _vh = 450; }
    else if (_wide || _split_zoom) { _vw = 1280; _vh = 360; }
    camera_set_view_size(view_camera[0], _vw, _vh);
    if (split_on) camera_set_view_size(split_cam, _vw, _vh);
    for (var _k = 0; _k < array_length(pl); _k++)
    {
        // Online, this PC shows only its own snake, in the one full view.
        if (net_mode != "" && _k != my_pid) continue;
        var _view = (net_mode != "") ? 0 : _k;
        var _p = pl[_k];
        // A snake that is out watches the other one.
        var _who = instance_exists(_p.inst) ? _p.inst : noone;
        // One player: while the partner is thrown and does its job, the camera follows it.
        if (net_mode == "" && instance_exists(buddy_focus)) _who = buddy_focus;
        if (_who == noone)
        {
            var _other = any_player_in();
            if (!is_undefined(_other) && instance_exists(_other.inst)) _who = _other.inst;
        }
        if (_who != noone)
        {
            var _tx = _who.x - _vw / 2 + _who.facing * 70;
            var _ty = _who.y - _vh / 2 - 20;
            // A boss up high (the bombard on its ship): the view rises to show it and the shore,
            // once this snake is near it (the bombard: down at its shore, not as soon as the
            // other snake wakes it).
            var _rise_x = 0;
            if (_boss_lock) _rise_x = variable_instance_exists(boss, "shore_x") ? boss.shore_x - 200 : boss.arena_x1 - 160;
            if (_boss_lock && !_wide && _who.x > _rise_x) _ty = min(_ty, boss.cam_lock_y);
            if (_wide && _who.x > _rise_x)
            {
                _ty = min(_ty, split_on ? boss.shore_y + 30 - _vh : boss.cam_lock_y);
                _tx = max(_tx, min(boss.x + 80 - _vw, _who.x - 80));
                // Once a snake is up on the deck, the view stays still on the deck (and the end
                // of the beach with the sunbather's umbrella beside it).
                if (variable_instance_exists(boss, "deck_view") && boss.deck_view)
                {
                    _tx = boss.x - _vw / 2;
                    _ty = split_on ? boss.y - 114 : boss.cam_lock_y;     // (each half: the deck in the middle, clear of the HUD)
                }
            }
            // Near a combo spot for a super gem up high: the view rises to show the ledge.
            // (A spring up on a high ledge: the view rises just enough to show the ledge.)
            // It never rises so far that the snake drops out of the bottom of the view (a split-screen
            // half is short: it can't always show both).
            var _keep_ty = _who.y + 56 - _vh;
            with (obj_combo_spot) if (!done && (goal == "gem" || goal == "spring" || (goal == "switch" && land_top > 0)) && abs(_who.x - x) < 360 && abs(_who.y - y) < 200) _ty = min(_ty, max(land_top - ((goal == "gem") ? 50 : 16), _keep_ty));
            _p.cam_x = cam_snap ? _tx : lerp(_p.cam_x, _tx, 0.1);
            _p.cam_y = cam_snap ? _ty : lerp(_p.cam_y, _ty, 0.12);
        }
        _p.cam_x = clamp(_p.cam_x, 0, lvl_w * TILE - _vw);
        _p.cam_y = clamp(_p.cam_y, 0, lvl_h * TILE - _vh);
        // An earthquake shakes the view (the camera's own position stays put).
        var _sx = (shake_t > 0) ? irandom_range(-5, 5) : 0;
        var _sy = (shake_t > 0) ? irandom_range(-4, 4) : 0;
        camera_set_view_pos(view_camera[_view], round(_p.cam_x) + _sx, round(_p.cam_y) + _sy);
    }
    cam_snap = false;
    if (shake_t > 0 && state == "play") shake_t--;
}
else
{
    // Title, credits, game over: drift along the level and bounce back at its end.
    var _span = lvl_w * TILE - 640;
    var _t = (title_pan mod (_span * 2));
    cam_x = (_t < _span) ? _t : _span * 2 - _t;
    cam_y = lvl_h * TILE - 360;
    cam_x = clamp(cam_x, 0, lvl_w * TILE - 640);
    cam_y = clamp(cam_y, 0, lvl_h * TILE - 360);
    camera_set_view_pos(view_camera[0], round(cam_x), round(cam_y));
}

// Online: send this step's news to the other PC.
net_update();
