package
{
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.net.SharedObject;
	import flash.system.ApplicationDomain;
	import flash.utils.Dictionary;
	import flash.utils.getDefinitionByName;
	
	import bronzeshark.utils.BronzesharkLevelManager;
	
	import citrus.core.CitrusObject;
	import citrus.core.IState;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.core.starling.StarlingState;
	import citrus.datastructures.PoolObject;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.CitrusSprite;
	import citrus.view.ISpriteView;
	
	import starling.display.Shape;

//	import starling.events.Event;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
	
		public var _shared:SharedObject;
		public var _saved:SharedObject;
		private var _commandDelegates:Dictionary;
		private var _editMode:Boolean;
		private var _drawEditor:starling.display.Shape;
		private var _selector:starling.display.Shape;
		private var _hilighter:Shape;
		private var _selected:ISpriteView;
		private var _hilighted:ISpriteView;
		private var _objects:Vector.<CitrusObject>;
		private var _translation:Point;
		private var _translator:Shape;
		private var isMouseDown:Boolean;
		
		public function ZenWarrior() {
			
			setUpStarling(true);
			
			_shared = SharedObject.getLocal("history");
			_saved =  SharedObject.getLocal("saved");
			_editMode = false;
	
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
			
			//all repeatable commands
			_commandDelegates = new Dictionary();
			_commandDelegates["pause"] = add;
//			_commandDelegates["goto"] = goToLevel;
			_commandDelegates["list"] = listLevels;
			_commandDelegates["generate"] = generateEnemies;
			_commandDelegates["zoom"] = zoom;
			_commandDelegates["godmode"] = godmode;
			_commandDelegates["position"] = position;
//			_commandDelegates["load"] = load;
//			_commandDelegates["save"] = save;
			_commandDelegates["add"] = add;
			_commandDelegates["set"] = handleConsoleSetCommand;
			_commandDelegates["get"] = handleConsoleGetCommand;
			_commandDelegates["adjust"] = adjust;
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
			console.addCommand("clear",clear);
			console.addCommand("edit",edit);
			console.addCommand("adjust",adjust);
	
		}
		
		private function edit():void
		{
			if(!_editMode){
				_editMode = true;
				playing = false;
				
				//setting up editor
				_drawEditor = new starling.display.Shape();
				_selector = new starling.display.Shape();
				_hilighter = new Shape();
				_translator = new Shape();
				_drawEditor.graphics.lineStyle(1*Math.pow(2,(state as StarlingGameState).zoom),0x0000ff,1);
				_selected = null;
				_hilighted = null;
				_translation = null;
				
				_objects = (state as StarlingState).objects;
				var poolList:Vector.<PoolObject> = (state as StarlingGameState).poolList;
				
				for(var j:int =  0; j< poolList.length; j++){
					poolList[j].foreachRecycled(function(obj:ISpriteView):Boolean{
						_objects.push(obj);
						return false;
					});
				}
				for(var i:int = 1, loop:Boolean = true; i < _objects.length && loop == true; i++){
				
					var cs:ISpriteView = _objects[i] as ISpriteView;
				
					if(cs){
						_drawEditor.graphics.drawRect(
							Math.floor(cs.x-cs.width/2), 
							Math.floor(cs.y-cs.height/2), 
							Math.floor(cs.width),
							Math.floor(cs.height));
					}
				}
				
				state.add(new CitrusSprite("_drawEditor",{x:0, y:0, view:_drawEditor}));
				state.add(new CitrusSprite("_selector"));
				state.add(new CitrusSprite("_hilighter"));
				state.add(new CitrusSprite("_translator"));
				stage.addEventListener(Event.ENTER_FRAME, mouseOver);
				stage.addEventListener(MouseEvent.MOUSE_UP, mouseUp);
				stage.addEventListener(MouseEvent.MOUSE_DOWN, mouseDown);
			}else{
				_editMode = false;
				playing = true;
				_objects = null;
				stage.removeEventListener(MouseEvent.MOUSE_DOWN, mouseDown);
				stage.removeEventListener(Event.ENTER_FRAME, mouseOver);
				stage.removeEventListener(MouseEvent.MOUSE_UP, mouseUp);
				state.getObjectByName("_drawEditor").kill = true;
				state.getObjectByName("_selector").kill = true;
				state.getObjectByName("_hilighter").kill = true;
				state.getObjectByName("_translator").kill = true;
			
			}
			
		}
		
		protected function mouseDown(event:MouseEvent):void
		{
			isMouseDown = true;
			
		}
		
		protected function mouseUp(event:MouseEvent):void
		{
			isMouseDown = false;
			
			_selector.graphics.clear();
			_selector.graphics.beginFill(0x0000ff,.2);
			
			var mouse:Point = (state as StarlingGameState).camera.pointFromLocal(mouseX,mouseY);
			
			for(var i:int = 1, loop:Boolean = true; i < _objects.length && loop == true; i++){
				var cs:ISpriteView = _objects[i] as ISpriteView;
				
				if(cs){
					if(new Rectangle(cs.x-cs.width/2, cs.y-cs.height/2,cs.width,cs.height).contains(mouse.x,mouse.y)){
						_selector.graphics.drawRect(
							Math.floor(cs.x-cs.width/2), 
							Math.floor(cs.y-cs.height/2), 
							Math.floor(cs.width),
							Math.floor(cs.height));
						_selected = cs;
						loop = false;	
					}
				}
			}
			if(loop){
				_selected = null;
			}else{
				trace((_selected as CitrusObject).name);
			}
	
			state.getObjectByName("_selector").kill = true;
			state.add(new CitrusSprite("_selector",{x:0, y:0, view:_selector}));
		}
		
		protected function mouseOver(event:Event):void
		{

			_hilighter.graphics.clear();
			_hilighter.graphics.beginFill(0x0000ff,.1);
			
			var mouse:Point = (state as StarlingGameState).camera.pointFromLocal(mouseX,mouseY);
			_objects = (state as StarlingState).objects;			
			
			for(var i:int = 1, loop:Boolean = true; i < _objects.length && loop == true; i++){
				var cs:ISpriteView = _objects[i] as ISpriteView;
				
				if(cs){
					if(new Rectangle(cs.x-cs.width/2, cs.y-cs.height/2,cs.width,cs.height).contains(mouse.x,mouse.y)){
						_hilighter.graphics.drawRect(
							Math.floor(cs.x-cs.width/2), 
							Math.floor(cs.y-cs.height/2), 
							Math.floor(cs.width),
							Math.floor(cs.height));
						_hilighted = cs;
						loop = false;	
					}
				}
			}
			
			state.getObjectByName("_hilighter").kill = true;
			state.add(new CitrusSprite("_hilighter",{x:0, y:0, view:_hilighter}));
			
			if(_selected && isMouseDown){
				_translator.graphics.clear();
				_translation = (state as StarlingGameState).camera.pointFromLocal(mouseX,mouseY);
				_translator.graphics.drawRect(
					Math.floor(_translation.x-_selected.width/2), 
					Math.floor(_translation.y-_selected.height/2), 
					Math.floor(_selected.width),
					Math.floor(_selected.height));
				_translator.graphics.lineStyle(1,0xff0000);
				_translator.graphics.beginFill(0xff0000,.2);
				state.getObjectByName("_translator").kill = true;
				state.add(new CitrusSprite("_translator",{x:0, y:0, view:_translator}));
			}
		}
		
		private function clear():void
		{
			_saved.data.saved = new Array();
		}
		
		private function add(className:String, ... args):void
		{
			var classRef:Class = getDefinitionByName(className) as Class;
			var params:Object = new Object();
			if(args.length%2==1)
				throw(new Error("Could not create "+className+
					". Mismatch between parameters and paramater values. Got : "+args.length + ", expected " + args.length+1));
			
			for(var i:int = 0; i < args.length; i+=2){
				params[args[i].toString] = args[i+1];
			}
			
			var obj:CitrusObject = new classRef(className,params);
			state.add(obj);
			trace(obj.name);
			
			if(_editMode){
				_objects = (state as StarlingState).objects;
				var poolList:Vector.<PoolObject> = (state as StarlingGameState).poolList;
				
				for(var j:int =  0; j< poolList.length; j++){
					poolList[j].foreachRecycled(function(obj:ISpriteView):Boolean{
						_objects.push(obj);
						return false;
					});
				}

			}
		}
		
		private function adjust(objectName:String, ... args):void
		{
			var object:CitrusObject = _state.getObjectByName(objectName);
			
			if (!object)
			{
				trace("Warning: There is no object named " + objectName);
				return;
			}
			
			if(args.length%2==1)
				throw(new Error("Could not adjust "+objectName+
					". Mismatch between parameters and paramater values. Got : "+args.length + ", expected " + args.length+1));
			
			for(var i:int = 0; i < args.length; i+=2){
				var value:Object;
				var paramName:String = args[i].toString();
				var paramValue:Object = args[i+1];
				
				if (paramValue == "true")
					value = true;
				else if (paramValue == "false")
					value = false;
				else
					value = paramValue;
				
				if (object.hasOwnProperty(paramName))
					object[paramName] = value;
				else
					trace("Warning: " + objectName + " has no parameter named " + paramName + ".");
			}
		}
		
		private function save(file:String = null):void
		{
		
			var cmds:Array =  _shared.data.history as Array;
			var saved:Array =  _saved.data.saved as Array;
			
			if(!saved){
				saved = new Array();
			}
			
			for(var i:int = cmds.length-2;
				cmds[i].indexOf("save")<0 && 
				cmds[i]!="clear" &&
				cmds[i].indexOf("load")<0
				&&  i>0;
				i--)
			{
				saved.push(cmds[i]);
			}
		
			if(file!=null){
				var savedinfo:String = "";
				for(i = 0;i<saved.length;i++){
					if(saved[i]!=null )
						savedinfo+=saved[i]+";";
				}
				var savefile:File =  File.applicationStorageDirectory.resolvePath(file);
				var stream:FileStream = new FileStream();
				stream.open(savefile, FileMode.WRITE);
				stream.writeUTF(savedinfo);
				stream.close();
			}
			
			
			trace(saved);
			_saved.data.saved = saved;
			_saved.flush();
		
			trace("Saved.");
		}
		
		private function load(file:String = null):void
		{
			var commands:Array;
			
			if(file!=null){
				//load the commands from file
				var savedinfo:String = "";
				var savefile:File =  File.applicationStorageDirectory.resolvePath(file);
				var stream:FileStream = new FileStream();
				
				try{
					stream.open(savefile, FileMode.READ);
					savedinfo = stream.readUTF();
					commands = savedinfo.split(";");
					_saved.data.saved = commands;
				}catch(e:Error){
					if(e.errorID == 3003){
						throw(e.getStackTrace().replace("exist.", "exist: " + savefile.nativePath));
					}
				}
			}else{
				//use the cached commands
				commands =  _saved.data.saved as Array;
			}
			
			run (commands);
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
		
		private function run(commands:Array):void{
			//simulate each command
			for(var i:int = 0;i<commands.length;i++){
				
				if(commands[i]!=null ){
					trace("Running command:",commands[i]);
					var args:Array = (commands[i] as String).split(" ");
					var command:String = args.shift();
					var com:Array = command.match(/\b.*\b/m);
					if(com)
 						command = com[0];
					trace("Regex conversion",command,command.length);
				
					var func:Function = _commandDelegates[command];
					
					if (func != null)
					{
						try
						{
							trace("Trying this command.");
							func.apply(state, args);
						}
						catch(e:ArgumentError)
						{
							if (e.errorID == 1063) //Argument count mismatch on [some function]. Expected [x], got [y]
							{
								trace(e.message);
								var expected:Number = Number(e.message.slice(e.message.indexOf("Expected ") + 9, e.message.lastIndexOf(";")));
								var lessArgs:Array = args.slice(0, expected);
								func.apply(state, lessArgs);
							}
						}
					}
				}	
			}
		}
		
		private function handleConsoleSetCommand(objectName:String, paramName:String, paramValue:String):void
		{
			var object:CitrusObject = _state.getObjectByName(objectName);
			
			if (!object)
			{
				trace("Warning: There is no object named " + objectName);
				return;
			}
			
			var value:Object;
			if (paramValue == "true")
				value = true;
			else if (paramValue == "false")
				value = false;
			else
				value = paramValue;
			
			if (object.hasOwnProperty(paramName))
				object[paramName] = value;
			else
				trace("Warning: " + objectName + " has no parameter named " + paramName + ".");
		}
		
		private function handleConsoleGetCommand(objectName:String, paramName:String):void
		{
			var object:CitrusObject = _state.getObjectByName(objectName);
			
			if (!object)
			{
				trace("Warning: There is no object named " + objectName);
				return;
			}
			
			if (object.hasOwnProperty(paramName))
				trace(objectName + " property:" + paramName + "=" + object[paramName]);	
			else
				trace("Warning: " + objectName + " has no parameter named " + paramName + ".");
		}
		
	}
	
	
}