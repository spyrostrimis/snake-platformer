event_inherited();
with (obj_player)
{
    if (remote) continue;
    var _k = array_get_index(other.riders, id);
    if (_k == -1)
    {
        // Just thrown up by the lift.
        if (other.squash > 0 && vy < -other.spring_power * 0.8 && abs(x - other.x) < 48) array_push(other.riders, id);
    }
    else if (vy >= -1) array_delete(other.riders, _k, 1);
    else
    {
        vx = 0;
        x = lerp(x, other.x, 0.2);
    }
}
