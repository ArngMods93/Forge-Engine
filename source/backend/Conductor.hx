package backend;

import flixel.FlxG;

/**
 * Keeps track of where we are in the song — BPM, step/beat length in ms,
 * and the current playback position. Every timing-sensitive system
 * (notes, camera bops, animations later on) should read from here
 * instead of poking FlxG.sound.music directly.
 */
class Conductor
{
	public static var bpm(default, set):Float = 100;
	public static var crochet:Float = 0; // ms per beat
	public static var stepCrochet:Float = 0; // ms per step (1/4 beat)
	public static var songPosition:Float = 0;
	public static var offset:Float = 0; // manual sync offset in ms, tweak if notes feel early/late

	static var manualTime:Float = 0; // fallback clock for when there's no audio loaded yet

	public static function set_bpm(value:Float):Float
	{
		bpm = value;
		crochet = (60 / bpm) * 1000;
		stepCrochet = crochet / 4;
		return bpm;
	}

	/**
	 * Call this every frame from PlayState.update(). If there's music
	 * playing we sync straight off of it; if not (no audio hooked up yet,
	 * or we're testing chart timing on its own), we fall back to counting
	 * elapsed time ourselves so notes still scroll properly.
	 */
	public static function update(elapsed:Float = 0):Void
	{
		if (FlxG.sound.music != null && FlxG.sound.music.playing)
		{
			songPosition = FlxG.sound.music.time + offset;
		}
		else
		{
			manualTime += elapsed * 1000;
			songPosition = manualTime + offset;
		}
	}

	public static function reset():Void
	{
		manualTime = 0;
		songPosition = 0;
	}
}
