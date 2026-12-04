// gfx_gi_light_add(x, y, radius, colour, alpha): one coloured bounce-light pool for this frame (room coords).
// Anyone may call it (lamps, neons, orbs, muzzle flashes) any time before gfx_gi_draw, which drains the queue.
// Pools off screen are skipped; past gfx_gi_max the rest are dropped.
var n = global.gfx_gi_n;
if (n >= global.gfx_gi_max || argument4 <= 0.01)
    exit;
if ((argument0 + argument2) < view_xview[0] || (argument0 - argument2) > (view_xview[0] + view_wview[0]))
    exit;
if ((argument1 + argument2) < view_yview[0] || (argument1 - argument2) > (view_yview[0] + view_hview[0]))
    exit;
global.gfx_gi_x[n] = argument0;
global.gfx_gi_y[n] = argument1;
global.gfx_gi_r[n] = argument2;
global.gfx_gi_c[n] = argument3;
global.gfx_gi_a[n] = argument4;
global.gfx_gi_n = n + 1;
