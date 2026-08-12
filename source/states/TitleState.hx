package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;
import objects.AtlasSprite;

/** Opening screen for Forge Engine's menu flow. */
class TitleState extends FlxState
{
	static inline var MENU_PATH:String = "assets/images/menu/";
	var prompt:FlxText;
	var elapsedSinceOpen:Float = 0;

	override public function create():Void
	{
		super.create();
		FlxG.cameras.bgColor = FlxColor.BLACK;

		var background = new FlxSprite().loadGraphic(MENU_PATH + "menuBG.png");
		background.setGraphicSize(FlxG.width, FlxG.height);
		background.updateHitbox();
		add(background);

		var logo = new AtlasSprite(55, 25).loadSparrow(MENU_PATH + "logoBumpin");
		logo.addLoop("bump", "logo bumpin");
		logo.animation.play("bump");
		logo.scale.set(0.48, 0.48);
		logo.updateHitbox();
		add(logo);

		var gf = new AtlasSprite(760, 250).loadSparrow(MENU_PATH + "gfDanceTitle");
		gf.addLoop("dance", "gfDance");
		gf.animation.play("dance");
		gf.scale.set(0.34, 0.34);
		gf.updateHitbox();
		add(gf);

		prompt = new FlxText(0, FlxG.height - 115, FlxG.width, "PRESS ENTER TO START");
		prompt.setFormat(null, 32, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		prompt.borderSize = 2;
		add(prompt);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		elapsedSinceOpen += elapsed;
		prompt.visible = Std.int(elapsedSinceOpen * 2) % 2 == 0;
		if (FlxG.keys.justPressed.ENTER)
			FlxG.switchState(new MainMenuState());
	}
}
