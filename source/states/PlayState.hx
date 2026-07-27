package states;

import flixel.FlxG;
import flixel.FlxState;
import flixel.group.FlxGroup.FlxTypedGroup;
import flixel.input.FlxInput.FlxInputState;
import flixel.input.keyboard.FlxKey;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import backend.Conductor;
import backend.Song;
import backend.Song.SwagSong;
import objects.Note;
import objects.StrumNote;

/**
 * The actual gameplay: loads a chart, spawns notes, scrolls them toward
 * the strumline, and reads input. No week-select, no story mode, no
 * character/animation hookups yet — just "load a song, play the notes."
 * Everything else builds on top of this once it's solid.
 */
class PlayState extends FlxState
{
	public static var SONG:SwagSong;
	public static var chartPath:String = "data/test/easy.json";

	var strumLineOpponent:FlxTypedGroup<StrumNote>;
	var strumLinePlayer:FlxTypedGroup<StrumNote>;
	var notes:FlxTypedGroup<Note>;

	var opponentStrumX:Float = 60;
	var playerStrumX:Float = FlxG.width - 260;
	var strumY:Float = 60;
	var strumSpacing:Float = 55;

	var scrollSpeed:Float = 1.0;
	var safeZoneMs:Float = 166; // hit window either side of the strumtime, ~10 frames at 60fps

	var scoreText:FlxText;
	var score:Int = 0;
	var misses:Int = 0;

	var keyBinds:Array<Array<FlxKey>> = [
		[FlxKey.LEFT, FlxKey.A],
		[FlxKey.DOWN, FlxKey.S],
		[FlxKey.UP, FlxKey.W],
		[FlxKey.RIGHT, FlxKey.D]
	];

	// Currently-held sustain per direction. This is the Haxe-native
	// replacement for what the old Lua "sustain stabilizer" script did
	// with holdTimer/paused animations — here it just tracks which hold
	// note is "in progress" for each arrow and resolves it every frame.
	var heldSustain:Array<Note> = [null, null, null, null];

	override public function create():Void
	{
		super.create();

		FlxG.cameras.bgColor = FlxColor.fromRGB(15, 15, 20);

		Conductor.reset();
		SONG = Song.loadFromJson(chartPath);
		Conductor.bpm = SONG.bpm;

		notes = new FlxTypedGroup<Note>();
		strumLineOpponent = new FlxTypedGroup<StrumNote>();
		strumLinePlayer = new FlxTypedGroup<StrumNote>();

		add(strumLineOpponent);
		add(strumLinePlayer);
		add(notes);

		generateStrumlines();
		generateSong();

		scoreText = new FlxText(0, FlxG.height - 40, FlxG.width, "Score: 0 | Misses: 0");
		scoreText.setFormat(null, 16, FlxColor.WHITE, "center");
		add(scoreText);

		var musicPath = "music/" + SONG.song + "/Inst.ogg";
		if (openfl.Assets.exists(musicPath))
		{
			FlxG.sound.playMusic(musicPath);
		}
		else
		{
			trace('No instrumental at $musicPath yet — notes will scroll off Conductor\'s manual clock instead.');
		}
	}

	function generateStrumlines():Void
	{
		for (i in 0...4)
		{
			var opp = new StrumNote(opponentStrumX + (i * strumSpacing), strumY, i, false);
			strumLineOpponent.add(opp);

			var ply = new StrumNote(playerStrumX + (i * strumSpacing), strumY, i, true);
			strumLinePlayer.add(ply);
		}
	}

	/**
	 * Walks the chart's sections and spawns a Note for every entry.
	 * `mustHitSection` decides which half of the 0-7 range belongs to the
	 * player for that section — this mirrors how Psych (and the base
	 * game) encode charts, so charts made for those should load as-is.
	 */
	function generateSong():Void
	{
		for (section in SONG.notes)
		{
			for (noteData in section.sectionNotes)
			{
				var strumTime:Float = noteData[0];
				var rawDir:Int = Std.int(noteData[1]);
				var sustainLength:Float = noteData.length > 2 ? noteData[2] : 0;
				var noteType:String = noteData.length > 3 ? Std.string(noteData[3]) : "";

				var dir:Int = rawDir % 4;
				// 0-3 respects mustHitSection as-is; 4-7 flips it. This is the
				// same convention Psych (and the base game) use.
				var mustPress:Bool = (rawDir < 4) ? section.mustHitSection : !section.mustHitSection;

				spawnNote(strumTime, dir, sustainLength, mustPress, noteType);
			}
		}
	}

	function spawnNote(strumTime:Float, dir:Int, sustainLength:Float, mustPress:Bool, noteType:String):Void
	{
		var note = new Note(strumTime, dir, sustainLength, mustPress);
		note.noteType = noteType;
		notes.add(note);

		// Sustain tail: extra thin segments trailing the head note, one per step.
		if (sustainLength > 0)
		{
			var steps:Int = Math.floor(sustainLength / Conductor.stepCrochet);
			for (s in 1...steps + 1)
			{
				var tailTime = strumTime + (s * Conductor.stepCrochet);
				var tailNote = new Note(tailTime, dir, 0, mustPress, true);
				notes.add(tailNote);
			}
		}
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		Conductor.update(elapsed);

		updateNotePositions();
		handleInput();

		scoreText.text = 'Score: $score | Misses: $misses';

		if (FlxG.keys.justPressed.ESCAPE)
		{
			if (FlxG.sound.music != null) FlxG.sound.music.stop();
			FlxG.switchState(new PlayState());
		}
	}

	function updateNotePositions():Void
	{
		notes.forEachAlive(function(note:Note)
		{
			var strum = note.mustPress ? strumLinePlayer.members[note.noteDir] : strumLineOpponent.members[note.noteDir];
			if (strum == null) return;

			var distance = (note.strumTime - Conductor.songPosition) * 0.45 * scrollSpeed;
			note.y = strum.y + distance;
			note.x = strum.x;

			note.canBeHit = Math.abs(note.strumTime - Conductor.songPosition) <= safeZoneMs;

			// Opponent notes auto-hit right on time, same as the base game.
			if (!note.mustPress && !note.wasHit && Conductor.songPosition >= note.strumTime)
			{
				note.wasHit = true;
				strumLineOpponent.members[note.noteDir].playConfirm();
				if (!note.isSustainNote) note.kill();
			}

			// Player notes that scrolled past without being hit.
			if (note.mustPress && !note.wasHit && !note.tooLate && Conductor.songPosition > note.strumTime + safeZoneMs)
			{
				note.tooLate = true;
				if (!note.isSustainNote)
				{
					note.alpha = 0.3;
					misses++;
					note.kill();
				}
			}
		});
	}

	function handleInput():Void
	{
		for (dir in 0...4)
		{
			var pressed = false;
			var justPressed = false;

			for (key in keyBinds[dir])
			{
				if (FlxG.keys.checkStatus(key, FlxInputState.PRESSED)) pressed = true;
				if (FlxG.keys.checkStatus(key, FlxInputState.JUST_PRESSED)) justPressed = true;
			}

			if (justPressed)
			{
				strumLinePlayer.members[dir].playConfirm();
				tryHitNote(dir);
			}
			else if (!pressed)
			{
				strumLinePlayer.members[dir].playStatic();
			}

			handleSustainHold(dir, pressed);
		}
	}

	function tryHitNote(dir:Int):Void
	{
		var closest:Note = null;
		var closestDiff:Float = safeZoneMs + 1;

		notes.forEachAlive(function(note:Note)
		{
			if (note.mustPress && !note.wasHit && note.noteDir == dir && !note.isSustainNote)
			{
				var diff = Math.abs(note.strumTime - Conductor.songPosition);
				if (diff <= safeZoneMs && diff < closestDiff)
				{
					closest = note;
					closestDiff = diff;
				}
			}
		});

		if (closest != null)
		{
			closest.wasHit = true;
			score += 100;
			closest.kill();
		}
		// Note: no ghost-tap penalty yet — pressing with nothing to hit is a
		// free no-op for now. Add a miss/penalty here once judgments exist.
	}

	/**
	 * Handles holding a key through a sustain note. This is the direct
	 * port of the old Lua "sustain stabilizer" logic (the `lol.lua` one):
	 * find the tail entering its window, and while the key stays down we
	 * keep consuming it; if it lets go too early, that's a miss.
	 */
	function handleSustainHold(dir:Int, keyPressed:Bool):Void
	{
		if (heldSustain[dir] == null || !heldSustain[dir].alive)
		{
			heldSustain[dir] = null;
			notes.forEachAlive(function(note:Note)
			{
				if (heldSustain[dir] == null && note.mustPress && note.isSustainNote && note.noteDir == dir && !note.wasHit)
				{
					if (Math.abs(note.strumTime - Conductor.songPosition) <= safeZoneMs)
					{
						heldSustain[dir] = note;
					}
				}
			});
		}

		var held = heldSustain[dir];
		if (held == null) return;

		if (keyPressed)
		{
			held.wasHit = true;
			held.kill();
			score += 10;
			strumLinePlayer.members[dir].playConfirm();
			heldSustain[dir] = null;
		}
		else if (Conductor.songPosition > held.strumTime + safeZoneMs)
		{
			// Slipped past without holding — counts as a miss, no combo-break drama yet.
			misses++;
			held.kill();
			heldSustain[dir] = null;
		}
	}
}
