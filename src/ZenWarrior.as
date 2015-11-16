package
{
	import flash.events.EventDispatcher;
	import flash.events.KeyboardEvent;
	import flash.net.SharedObject;
	import flash.system.ApplicationDomain;
	import flash.ui.Keyboard;
	import flash.utils.Dictionary;
	
	import bronzeshark.utils.BronzesharkLevelManager;
	
	import citrus.core.IState;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.objects.Box2DPhysicsObject;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
	
		public var _shared:SharedObject;
		public var _saved:SharedObject;
		private var _commandDelegates:Dictionary;
		
		//In your Main class :
		public function ZenWarrior() {
			
			setUpStarling(true);
			
			_shared = SharedObject.getLocal("history");
			_saved =  SharedObject.getLocal("saved");
			
			levelManager = new BronzesharkLevelManager(ALevel);
			levelManager.applicationDomain = ApplicationDomain.currentDomain; // to be able to load your SWF level on iOS
			levelManager.onLevelChanged.add(_onLevelChanged);
			levelManager.levels = [
				TestLevel
				,Level1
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
			
			_commandDelegates = new Dictionary();
			_commandDelegates["pause"] = add;
//			_commandDelegates["goto"] = goToLevel;
			_commandDelegates["list"] = listLevels;
			_commandDelegates["generate"] = generateEnemies;
			_commandDelegates["zoom"] = zoom;
			_commandDelegates["godmode"] = godmode;
			_commandDelegates["position"] = position;
			_commandDelegates["load"] = load;
			_commandDelegates["save"] = save;
			_commandDelegates["add"] = add;
			_commandDelegates["new"] = newSave;
//			_commandDelegates["clear"] = clear;
			
			console.addCommand("pause", pauseGame);
			console.addCommand("goto", goToLevel);
			console.addCommand("list", listLevels);
			console.addCommand("generate", generateEnemies);
			console.addCommand("zoom", zoom);
			console.addCommand("godmode",godmode);
			console.addCommand("position",position);
			console.addCommand("load",load);
			console.addCommand("save",save);
			console.addCommand("add",add);
			console.addCommand("new",newSave);
			console.addCommand("clear",clear);
	
		}
		
		private function clear():void
		{
			_saved.data.saved = new Array();
		}
		
		private function newSave():void
		{
			// TODO Auto Generated method stub
			
		}
		
		private function add():void
		{
			// TODO Auto Generated method stub
			
		}
		
		private function save():void
		{
			var commandsHistory:Array =  _shared.data.history as Array;
			var numCommandsInHistory:Number = commandsHistory.length;
			var i:Number = numCommandsInHistory-2;
			var saved:Array =  _saved.data.saved as Array;
			if(!saved){
				saved = new Array();
			}
			
			while((commandsHistory[i] as String)!="save" && 
				(commandsHistory[i] as String)!="clear" 
				&&  i>0){
				if((commandsHistory[i] as String)!="load")
					saved.push((commandsHistory[i] as String));
				trace(commandsHistory[i]);
				i--;
			}
		
			_saved.data.saved = saved;
			_saved.flush();
		
			trace("saving");
		}
		
		private function load():void
		{
		
			var saved:Array =  _saved.data.saved as Array;
			var i:Number = 0;
			
			trace(saved);
			
			//simulate each command
			for(;i<saved.length;i++){
				
				if(saved[i]!=null){
					trace(saved[i]);
					var args:Array = (saved[i] as String).split(" ");
					var command:String = args.shift();
					
					var func:Function = _commandDelegates[command];
					
					if (func != null)
					{
						try
						{
							func.apply(state, args);
						}
						catch(e:ArgumentError)
						{
							if (e.errorID == 1063) //Argument count mismatch on [some function]. Expected [x], got [y]
							{
								trace(e.message);
								var expected:Number = Number(e.message.slice(e.message.indexOf("Expected ") + 9, e.message.lastIndexOf(",")));
								var lessArgs:Array = args.slice(0, expected);
								func.apply(state, lessArgs);
							}
						}
					}
				}	
			}
			
		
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
			trace("Current Level:",levelManager.nameCurrentLevel);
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