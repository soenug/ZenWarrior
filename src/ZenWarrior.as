package
{
	import flash.display.Loader;
	import flash.net.URLRequest;
	
	import citrus.core.starling.StarlingCitrusEngine;
	import flash.display.StageDisplayState;
	import starling.core.Starling;
	import starling.display.Sprite;
	import flash.events.Event;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
		private var _starling:Starling;
		private var loader:Loader;
		public function ZenWarrior()
		{
			
			super();
			
//			state = new Assets.Level1.content();
//			loader = new Loader();
//			loader.contentLoaderInfo.addEventListener(Event.COMPLETE, onLoad);
//			loader.load(new Assets.Level1());
		}
		
		protected function onLoad(e:Event):void
		{
			setUpStarling(true);
//			state = new Assets.Level1();(e.target.loader.content);
//			
//			loader.removeEventListener(Event.COMPLETE, onLoad);
//			loader.unloadAndStop(true);
//			
		}
		
		override public function initialize():void {
			setUpStarling(true);
			
		}
//	
		override public function handleStarlingReady():void {
			state = new StarlingGameState();
		}
	}
}