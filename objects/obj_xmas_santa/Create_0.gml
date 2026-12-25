/// Santa's sleigh: flies across the view, wishes everyone a HO HO HO and drops a few gems.
image_speed = 0;
t = 0;
start_y = y;
dropped = 0;
next_t = 0;            // when the next gem may fall

/// True if a gem dropped now lands on something to stand on.
good_drop = function()
{
    with (obj_xmas_ctrl) return !is_undefined(gem_rest(other.x - 70, other.y + 34));
    return false;
};
