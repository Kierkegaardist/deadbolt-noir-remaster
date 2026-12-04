// DEADBOLT: Noir Remaster - Chapter atmospheres: per-frame state (oGfxEnv Step_0).
// Resolves the biome with the same chapter rules as oGfxPost's film grades, eases the fade-in,
// times the Ch1 siren wash, and steps the Apartment fireplace embers. Reads vanilla instances only through with().
if (!global.gfx_on || !global.gfx_weather || global.gfx_ext_active)
{
    global.gfx_atmo_biome = 0;
    exit;
}
var tb = 0;
if (room == rm_apt)
    tb = 5;
else if (room == rm_main)
    tb = 1;
else if (room == global.mission_room)
{
    var trs = string_lower(global.current_room_string);
    if (global.background_type == 4)
        tb = 4;
    else if (global.background_type == 3 || string_pos("lv3_", trs) == 1)
        tb = 3;
    else if (string_pos("lv2_", trs) == 1)
        tb = 2;
    else
        tb = 1;
}
if (tb != global.gfx_atmo_biome)
{
    global.gfx_atmo_biome = tb;
    global.gfx_atmo_k = 0;
}
if (tb == 0)
    exit;
if (instance_exists(oLoadRoom))
    global.gfx_atmo_k = 0;
else
    global.gfx_atmo_k = min(1, global.gfx_atmo_k + (1 / 90));
// Harbor fog anchor: vanilla oWater draws its surface at room_height - (96 + 8 sin f)
global.gfx_atmo_water_y = -1;
with (oWater)
    global.gfx_atmo_water_y = room_height - (96 + (8 * sin(degtorad(f))));
// Ch1: a far-off patrol car's red/blue wash every 25-60 s, drifting along the horizon
if (tb == 1)
{
    if (global.gfx_atmo_siren_t > 0)
    {
        global.gfx_atmo_siren_t--;
        global.gfx_atmo_siren_x += global.gfx_atmo_siren_d * 0.0008;
    }
    else
    {
        global.gfx_atmo_siren_cd--;
        if (global.gfx_atmo_siren_cd <= 0)
        {
            global.gfx_atmo_siren_cd = irandom_range(1500, 3600);
            global.gfx_atmo_siren_tm = irandom_range(300, 540);
            global.gfx_atmo_siren_t = global.gfx_atmo_siren_tm;
            global.gfx_atmo_siren_x = random_range(0.15, 0.85);
            global.gfx_atmo_siren_d = choose(-1, 1);
        }
    }
}
// Apartment: embers drift up off the fire, more and faster as global.flame_level rises; rare crackle pops
if (tb == 5)
{
    var tem = global.gfx_atmo_emb_max;
    for (var ei = 0; ei < tem; ei++)
    {
        if (global.gfx_atmo_emb_t[ei] > 0)
        {
            global.gfx_atmo_emb_t[ei]--;
            global.gfx_atmo_emb_x[ei] += global.gfx_atmo_emb_vx[ei] + (sin((current_time / 260) + (ei * 1.7)) * 0.12);
            global.gfx_atmo_emb_y[ei] += global.gfx_atmo_emb_vy[ei];
            global.gfx_atmo_emb_vx[ei] *= 0.97;
            global.gfx_atmo_emb_vy[ei] *= 0.985;
        }
    }
    var tfl = clamp(global.flame_level, 0, 1.3);
    if (tfl > 0.05)
    {
        with (oFireplace)
        {
            var tn = 0;
            var tpop = 0;
            if (random(1) < (0.04 + (0.2 * tfl)))
                tn = 1;
            if (random(1) < (0.006 * tfl))
            {
                tn = irandom_range(3, 6);
                tpop = 1;
            }
            repeat (tn)
            {
                var te = global.gfx_atmo_emb_i;
                global.gfx_atmo_emb_i = (te + 1) mod tem;
                global.gfx_atmo_emb_x[te] = x - 2 + random_range(-14, 14) * (0.5 + (0.5 * min(1, tfl)));
                global.gfx_atmo_emb_y[te] = y - 12 - random(6);
                global.gfx_atmo_emb_vx[te] = random_range(-0.35, 0.35) * (1 + (1.6 * tpop));
                global.gfx_atmo_emb_vy[te] = -random_range(0.35, 0.85) * (0.7 + (0.4 * tfl)) * (1 + (0.9 * tpop));
                global.gfx_atmo_emb_tm[te] = irandom_range(40, 90);
                global.gfx_atmo_emb_t[te] = global.gfx_atmo_emb_tm[te];
            }
        }
    }
}
