package states;

import flixel.FlxG;
import flixel.FlxSprite;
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
 * PlayState.hx - El motor principal de Forge Engine.
 * Maneja la lógica de juego, entrada de usuario y renderizado de sprites.
 * Combinación optimizada de lógica de colisiones y posicionamiento.
 */
class PlayState extends FlxState
{
	// Configuración de la canción
	public static var SONG:SwagSong;
	public static var chartPath:String = "data/Test/easy.json";

	// Grupos de objetos
	var strumLineOpponent:FlxTypedGroup<StrumNote>;
	var strumLinePlayer:FlxTypedGroup<StrumNote>;
	var notes:FlxTypedGroup<Note>;

	// Posicionamiento de las StrumLines (Ajustado para visibilidad)
	var opponentStrumX:Float = 100;
	var playerStrumX:Float = FlxG.width - 550; 
	var strumY:Float = 50;
	var strumSpacing:Float = 110; 

	// Parámetros de juego
	var scrollSpeed:Float = 1.0;
	var safeZoneMs:Float = 166; 

	// UI y Puntuación
	var scoreText:FlxText;
	var score:Int = 0;
	var misses:Int = 0;

	// Teclas (Psych Engine style)
	var keyBinds:Array<Array<FlxKey>> = [
		[FlxKey.LEFT, FlxKey.A],
		[FlxKey.DOWN, FlxKey.S],
		[FlxKey.UP, FlxKey.W],
		[FlxKey.RIGHT, FlxKey.D]
	];

	override public function create():Void
	{
		super.create();

		// Color de fondo oscuro (30, 30, 35) para contraste
		FlxG.cameras.bgColor = FlxColor.fromRGB(30, 30, 35);

		// Inicialización del Conductor y Carga de Canción
		Conductor.reset();
		SONG = Song.loadFromJson(chartPath);
		Conductor.bpm = SONG.bpm;
		scrollSpeed = SONG.speed;

		// Inicialización de grupos
		strumLineOpponent = new FlxTypedGroup<StrumNote>();
		strumLinePlayer = new FlxTypedGroup<StrumNote>();
		notes = new FlxTypedGroup<Note>();

		// El orden de ADD define las capas (Z-Index)
		add(strumLineOpponent);
		add(strumLinePlayer);
		add(notes);

		// Generación de elementos
		generateStrumlines();
		generateSong();

		// Setup de UI
		scoreText = new FlxText(0, FlxG.height - 50, FlxG.width, "Score: 0 | Misses: 0");
		scoreText.setFormat(null, 24, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		scoreText.borderSize = 1.5;
		add(scoreText);

		// Carga y reproducción de audio
		var instPath = "assets/music/" + SONG.song + "/Inst.ogg";
		trace("SONG.song = " + SONG.song);
		trace("Inst path = " + instPath);
		trace("Exists = " + openfl.Assets.exists(instPath));

		if (openfl.Assets.exists(instPath))
		{
			FlxG.sound.playMusic(instPath);
		}
		else
		{
			trace('No instrumental found at $instPath — check the path/casing against project.xml.');
		}
	}

	function generateStrumlines():Void
	{
		for (i in 0...4)
		{
			// Lado del Oponente
			var opp = new StrumNote(opponentStrumX + (i * strumSpacing), strumY, i);
			strumLineOpponent.add(opp);

			// Lado del Jugador
			var ply = new StrumNote(playerStrumX + (i * strumSpacing), strumY, i);
			strumLinePlayer.add(ply);
		}
	}

	function generateSong():Void
	{
		// Usamos un Array Dinámico para evitar errores de iteración
		var songData:Array<Dynamic> = SONG.notes;

		for (section in songData)
		{
			var sectionNotes:Array<Dynamic> = section.sectionNotes;

			for (n in sectionNotes)
			{
				var strumTime:Float = n[0];
				var rawData:Int = Std.int(n[1]);
				var sustainLength:Float = n[2];

				// Lógica de inversión de Psych Engine
				var mustPress:Bool = section.mustHitSection;
				if (rawData > 3) mustPress = !section.mustHitSection;

				spawnNote(strumTime, rawData % 4, sustainLength, mustPress);
			}
		}
	}

	function spawnNote(time:Float, data:Int, len:Float, player:Bool):Void
	{
		var note = new Note(time, data, player);
		notes.add(note);

		// Generación de la cola (sustain)
		if (len > 0)
		{
			var steps:Int = Math.floor(len / Conductor.stepCrochet);
			for (i in 1...steps + 1)
			{
				var isEnd = (i == steps);
				var tailTime = time + (i * Conductor.stepCrochet);
				var tailNote = new Note(tailTime, data, player, true);
				
				if (isEnd) tailNote.animation.play('end');
				
				notes.add(tailNote);
			}
		}
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);

		Conductor.update(elapsed);

		// Reinicio rápido con ESCAPE
		if (FlxG.keys.justPressed.ESCAPE)
		{
			if (FlxG.sound.music != null) FlxG.sound.music.stop();
			FlxG.switchState(new PlayState());
		}

		updateNotePositions();
		handleInput();

		scoreText.text = 'Score: $score | Misses: $misses';
	}

	function updateNotePositions():Void
	{
		notes.forEachAlive(function(n:Note)
		{
			// Selección de receptor destino
			var strum = n.mustPress ? strumLinePlayer.members[n.noteData] : strumLineOpponent.members[n.noteData];
			
			// Cálculo de posición Y
			var distance = (n.strumTime - Conductor.songPosition) * 0.45 * scrollSpeed;
			n.y = strum.y + distance;
			n.x = strum.x;

			// FIJAMOS canBeHit aquí para que handleInput sepa qué puede golpear (ventana de tiempo)
			n.canBeHit = (n.strumTime > Conductor.songPosition - safeZoneMs && n.strumTime < Conductor.songPosition + safeZoneMs);

			// Auto-hit para el oponente
			if (!n.mustPress && !n.wasHit && Conductor.songPosition >= n.strumTime)
			{
				opponentNoteHit(n);
			}

			// Lógica de Miss (nota que pasó de largo)
			if (n.mustPress && !n.wasHit && Conductor.songPosition > n.strumTime + safeZoneMs)
			{
				n.tooLate = true;
				if (!n.isSustainNote) 
				{
					misses++;
				}
				n.kill();
			}
		});
	}

	function opponentNoteHit(n:Note):Void
	{
		n.wasHit = true;
		strumLineOpponent.members[n.noteData].playConfirm();
		// Aquí se añadiría dad.playAnim en el futuro
		if (!n.isSustainNote) n.kill();
	}

	function goodNoteHit(n:Note):Void
	{
		n.wasHit = true;
		score += 100;
		strumLinePlayer.members[n.noteData].playConfirm();
		// Aquí se añadiría bf.playAnim en el futuro
		if (!n.isSustainNote) n.kill();
	}

	function handleInput():Void
	{
		for (dir in 0...4)
		{
			var pressed = false;
			var justPressed = false;

			// Chequeo de binds
			for (key in keyBinds[dir])
			{
				if (FlxG.keys.checkStatus(key, JUST_PRESSED)) justPressed = true;
				if (FlxG.keys.checkStatus(key, PRESSED)) pressed = true;
			}

			if (justPressed)
			{
				var closestNote:Note = null;
				var minDiff:Float = safeZoneMs + 1;

				notes.forEachAlive(function(n:Note)
				{
					// Buscamos la nota más cercana que esté dentro del rango canBeHit
					if (n.mustPress && !n.wasHit && n.noteData == dir && !n.isSustainNote && n.canBeHit)
					{
						var diff = Math.abs(n.strumTime - Conductor.songPosition);
						if (diff < minDiff)
						{
							closestNote = n;
							minDiff = diff;
						}
					}
				});

				if (closestNote != null)
					goodNoteHit(closestNote);
				else
					strumLinePlayer.members[dir].playPressed();
			}

			// Retorno a estado estático si se suelta la tecla
			if (!pressed)
			{
				if (strumLinePlayer.members[dir].animation.curAnim != null && strumLinePlayer.members[dir].animation.curAnim.name == 'pressed')
				{
					strumLinePlayer.members[dir].playStatic();
				}
			}
		}
	}
}