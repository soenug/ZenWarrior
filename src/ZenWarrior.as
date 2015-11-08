package
{
	import citrus.core.starling.StarlingCitrusEngine;
	import starling.core.Starling;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
		private var _starling:Starling;
		public function ZenWarrior()
		{
			super();
		}
		
		override public function initialize():void {
			setUpStarling(true);
			
		}
	
		override public function handleStarlingReady():void {
			state = new StarlingGameState();
		}
	}
}