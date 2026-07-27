package backend;

typedef SwagSong =
{
	var song:String;
	var notes:Array<SwagSection>;
	var bpm:Float;
	var needsVoices:Bool;
	var speed:Float;
}

typedef SwagSection =
{
	var sectionNotes:Array<Array<Dynamic>>;
	var lengthInSteps:Int;
	var typeOfSection:Int;
	var mustHitSection:Bool;
	var bpm:Float;
	var changeBPM:Bool;
	var gfSection:Bool;
}

/**
 * Loads and normalizes chart JSON. Built to read Psych Engine-style
 * charts directly, since that's the format most people already have
 * charts in — no reason to invent our own when we can just be compatible.
 *
 * A note entry inside `sectionNotes` looks like:
 *   [strumTime, noteData, sustainLength, noteType]
 *
 * `noteData` 0-3 or 4-7 tells you which side of the screen the note
 * belongs to; which range means "player" flips depending on whether
 * `mustHitSection` is true for that section. See PlayState.generateSong
 * for how that gets resolved.
 */
class Song
{
	public static function loadFromJson(jsonPath:String):SwagSong
	{
		var rawJson:String = openfl.Assets.getText(jsonPath);
		var parsed:Dynamic = haxe.Json.parse(rawJson);

		// Psych (and most FNF forks) wrap the actual chart data in a "song" key.
		// Support both, just in case someone hands us an unwrapped chart.
		var songData:Dynamic = Reflect.hasField(parsed, "song") ? Reflect.field(parsed, "song") : parsed;

		return cast songData;
	}
}
