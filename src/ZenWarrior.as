package
{
	import flash.system.ApplicationDomain;
	
	import bronzeshark.utils.BronzesharkLevelManager;
	
	import citrus.core.IState;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.core.starling.StarlingState;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.rube.IRubeObject;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
	
		//In your Main class :
		public function ZenWarrior() {
			
			setUpStarling(true);
			
			levelManager = new BronzesharkLevelManager(ALevel);
			levelManager.applicationDomain = ApplicationDomain.currentDomain; // to be able to load your SWF level on iOS
			levelManager.onLevelChanged.add(_onLevelChanged);
			levelManager.levels = [
				 Level1
				,TestLevel
			];
			levelManager.gotoLevel(); //load the first level, you can change the index. You can also call it later.
			
			addConsoleCommands();
		}
	
		private function _onLevelChanged(lvl:ALevel):void {
			trace("level changed");
			
//			(state as StarlingState).dispose();
			state = lvl;
			
			lvl.lvlEnded.add(_nextLevel);
			lvl.restartLevel.add(_restartLevel);
		}
		
		private function _nextLevel():void {
			trace("next level");
			
			levelManager.nextLevel();
		}
		
		private function _restartLevel():void {
			trace("restart level");
			
			state = levelManager.currentLevel as IState;
		}
		
		private function addConsoleCommands():void{
			console.addCommand("pause", pauseGame);
			console.addCommand("goto", goToLevel);
			console.addCommand("list", listLevels);
			console.addCommand("generate", generateEnemies);
			console.addCommand("zoom", zoom);
			console.addCommand("godmode",godmode);
			console.addCommand("position",position);
		}
		
		private function position(i:int, x:Number, y:Number):void
		{
			var rb:Box2DPhysicsObject = (state as ALevel).vRubeObjects[i] as Box2DPhysicsObject;
			rb.offsetX = x;
			rb.offsetY = y;
		}
		
		private function godmode():void
		{
			var player:Player = (state as StarlingGameState).player;
//			player.healthRegen = 1 << 30;
			player.defense *= -1;
		}
		
		private function zoom(zoom:Number):void
		{
			(state as StarlingGameState).updateCamera(zoom);
		}
		
		private function generateEnemies(count:int):void
		{
			(state as StarlingGameState).generateThrowingEnemy(count);
			
		}
		
		private function listLevels():void
		{
			trace("Game Levels:",levelManager.levels);
//			trace("Current Level:",levelManager.nameCurrentLevel);
			trace("Level Index:",levelManager.currentIndex);
		}
		
		private function goToLevel(level:uint):void{
			levelManager.gotoLevel(level);;
		}
		
		private function pauseGame():void{
			playing = !playing;
		}
		
	}
	
	
}