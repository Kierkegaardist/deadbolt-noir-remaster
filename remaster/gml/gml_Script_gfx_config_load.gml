// Loads DEADBOLT: Noir Remaster user preferences from remaster.ini (separate from SaveN.sav).
ini_open("remaster.ini");
global.gfx_on = clamp(round(ini_read_real("Remaster", "enabled", 1)), 0, 1);
global.gfx_qual = clamp(round(ini_read_real("Remaster", "quality", 2)), 0, 2);
global.gfx_preset = clamp(round(ini_read_real("Remaster", "preset", 0)), 0, 3);
global.gfx_bloom = clamp(ini_read_real("Remaster", "bloom", 1.0), 0, 1.5);
global.gfx_vol = clamp(ini_read_real("Remaster", "volumetrics", 1.0), 0, 1.5);
global.gfx_grain = clamp(ini_read_real("Remaster", "grain", 1.0), 0, 1.5);
global.gfx_shade = clamp(round(ini_read_real("Remaster", "shading", 1)), 0, 1);
global.gfx_weather = clamp(round(ini_read_real("Remaster", "weather", 1)), 0, 1);
global.gfx_vfx = clamp(round(ini_read_real("Remaster", "vfx", 1)), 0, 1);
global.gfx_gi_on = clamp(round(ini_read_real("Remaster", "gi", 1)), 0, 1);
global.gfx_cshad_on = clamp(round(ini_read_real("Remaster", "cast_shadows", 1)), 0, 1);
global.gfx_hud_remaster = clamp(round(ini_read_real("Remaster", "hud_remaster", 1)), 0, 1);
ini_close();
