/// The doorway out of the secret place: it appears once the present is open, and sends each
/// snake that steps in back down to the main level (obj_xmas_home).
image_speed = 0;
grown = 0;              // 0: not there yet, 1: open
growing = false;

appear = function()
{
    if (growing) return;
    growing = true;
    xmas_sfx("magic");
};
