package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/** Selects the currently available chart and launches gameplay. */
class FreeplayState extends FlxState
{
	static inline var MENU_PATH:String = "assets/images/menu/";
	static inline var TEST_CHART:String = "data/Test/easy.json";

	override public function create():Void
	{
		super.create();
		var background = new FlxSprite().loadGraphic(MENU_PATH + "menuBGBlue.png");
		background.setGraphicSize(FlxG.width, FlxG.height);
		background.updateHitbox();
		add(background);

		var title = new FlxText(0, 95, FlxG.width, "FREEPLAY");
		title.setFormat(null, 52, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		title.borderSize = 3;
		add(title);

		var song = new FlxText(0, 300, FlxG.width, "> TEST - EASY <");
		song.setFormat(null, 42, FlxColor.YELLOW, "center", OUTLINE, FlxColor.BLACK);
		song.borderSize = 2;
		add(song);

		var difficulty = new FlxSprite(FlxG.width / 2 - 95, 375).loadGraphic(MENU_PATH + "menudifficulties/easy.png");
		difficulty.setGraphicSize(190);
		difficulty.updateHitbox();
		add(difficulty);

		var hint = new FlxText(0, FlxG.height - 95, FlxG.width, "ENTER: PLAY    ESC: BACK");
		hint.setFormat(null, 22, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		hint.borderSize = 1;
		add(hint);
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.keys.justPressed.ENTER)
		{
			PlayState.chartPath = TEST_CHART;
			FlxG.switchState(new PlayState());
		}
		if (FlxG.keys.justPressed.ESCAPE)
			FlxG.switchState(new MainMenuState());
	}
}
