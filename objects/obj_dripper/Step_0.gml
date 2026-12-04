var _g = obj_game;
if (_g.state != "play" || _g.net_mode == "client") exit;
if ((_g.frame + phase) mod period == 0)
{
    // Only when a snake is around to see it.
    var _near = false;
    with (obj_player) if (abs(x - other.x) < 600 && abs(y - other.y) < 400) _near = true;
    if (_near)
    {
        var _h = instance_create_layer(x, y + 8, "Instances", obj_hazard);
        _h.sprite_index = spr_lavadrop;
        _h.vx = 0;
        _h.vy = 1;
        _h.grav = 0.32;
        _h.spin = false;
        _h.image_angle = 0;
        _h.life = 240;
        _h.net_id = _g.net_next_id++;
    }
}
