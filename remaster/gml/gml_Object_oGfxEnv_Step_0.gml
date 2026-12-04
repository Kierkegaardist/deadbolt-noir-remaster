// oGfxEnv Step_0: Ambient distant storm lightning & oGfxEnvFx keepalive.
if (!instance_exists(oGfxMid))
    instance_create(0, 0, oGfxMid);
if (!instance_exists(oGfxEnvFx))
    instance_create(0, 0, oGfxEnvFx);
if (!global.gfx_ext_active)
{
    gfx_decal_step();
    gfx_arch_step();
    gfx_feel_step();
    gfx_atmo_step();
    gfx_dest_step();
    gfx_comb_step();
    gfx_trac_step();
    gfx_life_step();
}
if (!global.gfx_on || !global.gfx_weather || global.gfx_ext_active)
    exit;
if (bolt_t > 0)
    bolt_t--;
// Distant atmospheric thunder flashes in outdoor/urban night missions & Hard Mode (never in Astral bg 4)
if (room == global.mission_room && global.background_type != 4)
{
    storm_cd--;
    if (storm_cd <= 0)
    {
        storm_cd = irandom_range(420, 960);
        if (global.hard_mode)
            storm_cd = irandom_range(180, 460);
        global.gfx_flash_l = max(global.gfx_flash_l, 0.72 + (0.25 * global.hard_mode));
        bolt_t = 14;
        bolt_n = 0;
        var tbx = random_range(0.12, 0.88);
        var tby = 0.04;
        while (tby < 0.62 && bolt_n < 18)
        {
            bolt_x[bolt_n] = tbx;
            bolt_y[bolt_n] = tby;
            bolt_n++;
            tbx += random_range(-0.028, 0.028);
            tby += random_range(0.025, 0.055);
        }
    }
}
