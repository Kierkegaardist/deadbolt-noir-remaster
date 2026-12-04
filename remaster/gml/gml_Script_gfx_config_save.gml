// Persists DEADBOLT: Noir Remaster user preferences to remaster.ini.
ini_open("remaster.ini");
ini_write_real("Remaster", "enabled", global.gfx_on);
ini_write_real("Remaster", "quality", global.gfx_qual);
ini_write_real("Remaster", "preset", global.gfx_preset);
ini_write_real("Remaster", "bloom", global.gfx_bloom);
ini_write_real("Remaster", "volumetrics", global.gfx_vol);
ini_write_real("Remaster", "grain", global.gfx_grain);
ini_write_real("Remaster", "shading", global.gfx_shade);
ini_write_real("Remaster", "weather", global.gfx_weather);
ini_write_real("Remaster", "vfx", global.gfx_vfx);
ini_write_real("Remaster", "gi", global.gfx_gi_on);
ini_write_real("Remaster", "cast_shadows", global.gfx_cshad_on);
ini_write_real("Remaster", "hud_remaster", global.gfx_hud_remaster);
ini_close();
