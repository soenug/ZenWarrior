package
{
	import flash.display.Sprite;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import starling.core.Starling;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.sounds.CitrusSound;
	
	[SWF(width="5", height="300", frameRate="60", backgroundColor="#ffffff")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
		
		
		private var _starling:Starling;
		public function ZenWarrior()
		{
//			super();
//			
//			// support autoOrients
//			stage.align = StageAlign.TOP_LEFT;
			//stage.displayState.FULL_SCREEN;
			stage.scaleMode = StageScaleMode.SHOW_ALL;
//			_starling = new Starling(Game, stage);
//			_starling.start();
			
		}
		
		override public function initialize():void {
			sound.addSound("MenuMusic", { sound:"media/sounds/sacredgrove.wav" ,loops:-1 });

			setUpStarling(true);
			
		}
	
		override public function handleStarlingReady():void {
			state = new StarlingGameState();
		}
	}
}