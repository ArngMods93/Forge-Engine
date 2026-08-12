package backend;

import flixel.FlxG;
import flixel.sound.FlxSound;
import openfl.Assets;

/**
 * Manejo de voces al estilo Psych/FNF:
 * - Track de voz por lado (player / opponent) cuando el chart trae Voices-Player / Voices-Opponent.
 * - Fallback a un único Voices.ogg (mezcla completa) cuando el chart es viejo.
 * - `missPlayer()` / `missOpponent()` silencian el lado que acaba de fallar
 *   (o el track combinado si es Voices.ogg único) para que no se escuche
 *   al personaje "cantando" una nota que en realidad no tocó.
 * - `hitPlayer()` / `hitOpponent()` restauran el volumen.
 *
 * Antes esto no existía y por eso parecía que "BF cantaba las notas de dad":
 * ambos tracks corrían siempre a full volumen sin importar quién tocaba o
 * fallaba, así que cualquier miss dejaba la voz sonando como si el personaje
 * la hubiera cantado bien.
 */
class VocalsHandler
{
	public var player:FlxSound;
	public var opponent:FlxSound;

	// true cuando ambos lados comparten el mismo track (Voices.ogg viejo).
	public var combined(default, null):Bool = false;

	public function new() {}

	public function load(songName:String):Void
	{
		var playerPath = "assets/songs/" + songName + "/Voices-Player.ogg";
		var opponentPath = "assets/songs/" + songName + "/Voices-Opponent.ogg";
		var singlePath = "assets/songs/" + songName + "/Voices.ogg";

		if (Assets.exists(playerPath))
		{
			player = FlxG.sound.load(playerPath);
		}
		else if (Assets.exists(singlePath))
		{
			player = FlxG.sound.load(singlePath);
			combined = true;
		}
		else
		{
			trace('VocalsHandler: no player/single voices for $songName');
		}

		if (!combined && Assets.exists(opponentPath))
		{
			opponent = FlxG.sound.load(opponentPath);
		}
	}

	/** Arrancar en sync — llamar justo después de FlxG.sound.playMusic. */
	public function play():Void
	{
		if (player != null) player.play();
		if (opponent != null) opponent.play();
		resyncToMusic();
	}

	public function stop():Void
	{
		if (player != null) player.stop();
		if (opponent != null) opponent.stop();
	}

	public function pause():Void
	{
		if (player != null) player.pause();
		if (opponent != null) opponent.pause();
	}

	public function resyncToMusic():Void
	{
		var music = FlxG.sound.music;
		if (music == null) return;
		var t = music.time;
		if (player != null && Math.abs(player.time - t) > 20) player.time = t;
		if (opponent != null && Math.abs(opponent.time - t) > 20) opponent.time = t;
	}

	// ---- Miss / hit control ------------------------------------------------

	public function missPlayer():Void
	{
		if (player != null) player.volume = 0;
	}

	public function hitPlayer():Void
	{
		if (player != null) player.volume = 1;
	}

	public function missOpponent():Void
	{
		// En modo combined, silenciar mutearía TAMBIÉN a BF — no queremos eso,
		// así que en ese caso ignoramos misses del oponente.
		if (combined) return;
		if (opponent != null) opponent.volume = 0;
	}

	public function hitOpponent():Void
	{
		if (combined) return;
		if (opponent != null) opponent.volume = 1;
	}
}
