package states;

import flixel.FlxG;
import flixel.FlxSprite;
import flixel.FlxState;
import flixel.text.FlxText;
import flixel.util.FlxColor;

/** Visual week selector. All weeks currently route to the Test chart. */
class StoryMenuState extends FlxState
{
	static inline var MENU_PATH:String = "assets/images/menu/";
	static inline var TEST_CHART:String = "data/Test/easy.json";
	var weeks:Array<String> = ["tutorial", "week1", "week2", "week3", "week4", "week5", "week6", "week7", "weekend1"];
	var preview:FlxSprite;
	var weekLabel:FlxText;
	var selected:Int = 0;

	override public function create():Void
	{
		super.create();
		var background = new FlxSprite().loadGraphic(MENU_PATH + "menuBGMagenta.png");
		background.setGraphicSize(FlxG.width, FlxG.height);
		background.updateHitbox();
		add(background);

		var title = new FlxText(0, 45, FlxG.width, "STORY MODE");
		title.setFormat(null, 48, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		title.borderSize = 3;
		add(title);

		preview = new FlxSprite();
		add(preview);
		weekLabel = new FlxText(0, 575, FlxG.width, "");
		weekLabel.setFormat(null, 32, FlxColor.YELLOW, "center", OUTLINE, FlxColor.BLACK);
		weekLabel.borderSize = 2;
		add(weekLabel);

		var hint = new FlxText(0, 660, FlxG.width, "LEFT / RIGHT: WEEK    ENTER: PLAY TEST CHART    ESC: BACK");
		hint.setFormat(null, 18, FlxColor.WHITE, "center", OUTLINE, FlxColor.BLACK);
		hint.borderSize = 1;
		add(hint);
		refreshWeek();
	}

	override public function update(elapsed:Float):Void
	{
		super.update(elapsed);
		if (FlxG.keys.justPressed.LEFT)
		{
			selected = (selected - 1 + weeks.length) % weeks.length;
			refreshWeek();
		}
		if (FlxG.keys.justPressed.RIGHT)
		{
			selected = (selected + 1) % weeks.length;
			refreshWeek();
		}
		if (FlxG.keys.justPressed.ENTER)
		{
			PlayState.chartPath = TEST_CHART;
			FlxG.switchState(new PlayState());
		}
		if (FlxG.keys.justPressed.ESCAPE)
			FlxG.switchState(new MainMenuState());
	}

	function refreshWeek():Void
	{
		preview.loadGraphic(MENU_PATH + "storymenu/" + weeks[selected] + ".png");
		preview.setGraphicSize(500, 470);
		preview.updateHitbox();
		preview.screenCenter(X);
		preview.y = 100;
		weekLabel.text = "WEEK " + (selected + 1) + ": " + weeks[selected].toUpperCase();
	}
}
