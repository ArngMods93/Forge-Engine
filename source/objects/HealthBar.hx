package objects;

import flixel.group.FlxSpriteGroup;
import flixel.FlxSprite;
import flixel.math.FlxRect;
import flixel.math.FlxMath;
import flixel.util.FlxColor;

/**
 * The health bar. Two flat-colored strips for now (no art yet, same deal
 * as the notes before they got real sprites) — the background represents
 * the opponent's side, and a clipped foreground strip grows or shrinks
 * from the right to represent the player's side.
 *
 * Health runs 0 - 2, with 1 as dead even: 0 means the opponent's about to
 * win, 2 means the player is. Same range the base game and Psych use, so
 * damage/heal values from real charts and note hits behave as expected.
 */
class HealthBar extends FlxSpriteGroup
{
	public var healthValue(default, set):Float = 1;
	public var barWidth(default, null):Int;
	public var barHeight(default, null):Int;

	var background:FlxSprite; // opponent's color, full width, sits behind
	var fill:FlxSprite; // player's color, clipped to show only their share

	public function new(x:Float, y:Float, width:Int = 600, height:Int = 20,
        opponentColor:FlxColor = 0xFFFF0000, playerColor:FlxColor = 0xFF00FF00)
	{
		super();

		barWidth = width;
		barHeight = height;

		background = new FlxSprite(0, 0);
		background.makeGraphic(width, height, opponentColor);
		add(background);

		fill = new FlxSprite(0, 0);
		fill.makeGraphic(width, height, playerColor);
		add(fill);

		setPosition(x, y);
		updateFill();
	}

	function set_healthValue(value:Float):Float
	{
		healthValue = FlxMath.bound(value, 0, 2);
		updateFill();
		return healthValue;
	}

	function updateFill():Void
	{
		// 0 = opponent owns the whole bar, 2 = player owns the whole bar
		var percent:Float = healthValue / 2;
		var fillWidth:Int = Math.round(barWidth * percent);

		// Player's share grows in from the right — same convention the
		// base game and Psych use for their health bars.
		fill.clipRect = new FlxRect(barWidth - fillWidth, 0, fillWidth, barHeight);
	}

	public function damage(amount:Float):Void
	{
		healthValue -= amount;
	}

	public function heal(amount:Float):Void
	{
		healthValue += amount;
	}
}
