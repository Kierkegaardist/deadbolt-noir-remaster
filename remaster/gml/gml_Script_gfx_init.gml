// DEADBOLT: Noir Remaster - Core Initialization
// Pure GMS 1.x
global.gfx_inited = 1;
global.gfx_on = 1;
global.gfx_qual = 2;
global.gfx_qual_name[0] = "LOW";
global.gfx_qual_name[1] = "HIGH";
global.gfx_qual_name[2] = "ULTRA";
global.gfx_preset = 0;
global.gfx_preset_name[0] = "NOIR REMASTER";
global.gfx_preset_name[1] = "NEON OVERDRIVE";
global.gfx_preset_name[2] = "SIN CITY NOIR";
global.gfx_preset_name[3] = "GRITTY 35MM";
global.gfx_bloom = 1.0;
global.gfx_vol = 1.0;
global.gfx_grain = 1.0;
global.gfx_shade = 1;
global.gfx_weather = 1;
global.gfx_vfx = 1;
global.gfx_split = 0;
global.gfx_split_x = 0.5;
global.gfx_flash_l = 0;
global.gfx_kick = 0;
global.gfx_ext_active = 0;
global.gfx_muzzle_t = 0;
global.gfx_muzzle_x = 0;
global.gfx_muzzle_y = 0;
global.gfx_muzzle_c = make_color_rgb(255, 200, 110);
// Pooled volumetric gunsmoke puffs (zero object overhead; drifts upward & catches nearby lamp color)
global.gfx_smk_max = 48;
global.gfx_smk_i = 0;
for (var gsi = 0; gsi < global.gfx_smk_max; gsi++)
{
    global.gfx_smk_x[gsi] = 0;
    global.gfx_smk_y[gsi] = 0;
    global.gfx_smk_vx[gsi] = 0;
    global.gfx_smk_vy[gsi] = 0;
    global.gfx_smk_r[gsi] = 6;
    global.gfx_smk_t[gsi] = 0;
    global.gfx_smk_tm[gsi] = 1;
    global.gfx_smk_c[gsi] = c_ltgray;
}
// Pooled transient dynamic light flashes (gunshots, explosions, impact bursts)
global.gfx_pl_max = 12;
global.gfx_pl_i = 0;
for (var gpi = 0; gpi < global.gfx_pl_max; gpi++)
{
    global.gfx_pl_x[gpi] = 0;
    global.gfx_pl_y[gpi] = 0;
    global.gfx_pl_r[gpi] = 64;
    global.gfx_pl_t[gpi] = 0;
    global.gfx_pl_tm[gpi] = 1;
    global.gfx_pl_c[gpi] = make_color_rgb(255, 210, 120);
}
gfx_arch_init();
gfx_cshad_init();
gfx_shd_init();
gfx_gi_init();
gfx_decal_init();
gfx_feel_init();
gfx_atmo_init();
gfx_dest_init();
gfx_comb_init();
gfx_trac_init();
gfx_life_init();
gfx_config_load();
