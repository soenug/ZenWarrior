package
{
	import flash.display.Sprite;
	import flash.display.StageAlign;
	import flash.display.StageScaleMode;
	import starling.core.Starling;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.sounds.CitrusSound;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
		private var _starling:Starling;
		public function ZenWarrior()
		{
			stage.scaleMode = StageScaleMode.SHOW_ALL;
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