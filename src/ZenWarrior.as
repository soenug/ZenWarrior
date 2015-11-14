package
{
	import flash.display.Loader;
	import flash.system.ApplicationDomain;
	
	import citrus.core.IState;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.utils.LevelManager;
	
	import starling.core.Starling;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
		private var _starling:Starling;
		private var loader:Loader;
		//In your Main class :
		public function ZenWarrior() {
			
			levelManager = new LevelManager(ALevel);
			levelManager.applicationDomain = ApplicationDomain.currentDomain; // to be able to load your SWF level on iOS
			levelManager.onLevelChanged.add(_onLevelChanged);
			levelManager.levels = [
				 [Level1,Level1]
				,[TestLevel,TestLevel]
			];
			levelManager.gotoLevel(); //load the first level, you can change the index. You can also call it later.
		}
		
		private function _onLevelChanged(lvl:ALevel):void {
			
			state = lvl;
			
			lvl.lvlEnded.add(_nextLevel);
			lvl.restartLevel.add(_restartLevel);
		}
		
		private function _nextLevel():void {
			
			levelManager.nextLevel();
		}
		
		private function _restartLevel():void {
			
			state = levelManager.currentLevel as IState;
			Assets.loadDynamicTextures();
		}
		
		// Note that you must create an abstract class : Level1 and Level2 extends ALevel 
		// which extends the State or StarlingState class. From our example :
		
	}
	
	
}