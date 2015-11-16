package
{
	import flash.display.Shape;
	import flash.events.MouseEvent;
	import flash.filesystem.File;
	import flash.filesystem.FileMode;
	import flash.filesystem.FileStream;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.net.SharedObject;
	import flash.system.ApplicationDomain;
	import flash.system.Capabilities;
	import flash.utils.Dictionary;
	import flash.utils.getDefinitionByName;
	import flash.utils.getQualifiedClassName;
	import flash.utils.getQualifiedSuperclassName;
	
	import bronzeshark.utils.BronzesharkLevelManager;
	
	import citrus.core.CitrusObject;
	import citrus.core.IState;
	import citrus.core.State;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.core.starling.StarlingState;
	import citrus.objects.APhysicsObject;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.CitrusSprite;
	import citrus.view.ISpriteView;
	import citrus.view.starlingview.StarlingCamera;
	import citrus.view.starlingview.StarlingView;
	
	import starling.display.Shape;
	import starling.display.Sprite;
	import starling.events.Event;
	
	[SWF(backgroundColor="#222222", frameRate="60", width="800", height="600")]
	public class ZenWarrior extends StarlingCitrusEngine
	{
	
		public var _shared:SharedObject;
		public var _saved:SharedObject;
		private var _commandDelegates:Dictionary;
		private var _editMode:Boolean;
		private var _drawEditor:starling.display.Shape;
		private var _selector:starling.display.Shape;
		
		public function ZenWarrior() {
			
			setUpStarling(true);
			
			_shared = SharedObject.getLocal("history");
			_saved =  SharedObject.getLocal("saved");
			_editMode = false;
			_drawEditor = new starling.display.Shape();
			_selector = new starling.display.Shape();
			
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
				
//				var starlingShape:starling.display.Shape = new starling.display.Shape();
				_drawEditor.graphics.lineStyle(1,0x0000ff,1);
				var objects:Vector.<CitrusObject> = (state as StarlingState).objects;
				for(var i:int = 1, loop:Boolean = true; i < objects.length && loop == true; i++){
				
					var cs:ISpriteView = objects[i] as ISpriteView;
				
					if(cs){
						_drawEditor.graphics.drawRect(cs.x-cs.width/2, cs.y-cs.height/2, cs.width,cs.height);
					}
				}
				
				state.add(new CitrusSprite("_drawEditor",{x:0, y:0, view:_drawEditor}));
				state.add(new CitrusSprite("_selector"));
				stage.addEventListener(MouseEvent.MOUSE_OVER, mouseOver);
				stage.addEventListener(MouseEvent.MOUSE_UP, mouseUp);
			}else{
				_editMode = false;
				playing = true;
				state.remove(state.getObjectByName("_drawEditor"));
				state.remove(state.getObjectByName("_selector"));
				stage.removeEventListener(MouseEvent.MOUSE_OVER, mouseOver);
				stage.removeEventListener(MouseEvent.MOUSE_UP, mouseUp);
			}
			
		}
		
		protected function mouseUp(event:MouseEvent):void
		{
			trace("mouse released at", mouseX,mouseY);
	
			_selector.graphics.clear();
			_selector.graphics.beginFill(0x0000ff,.1);
			
			var mouse:Point = (state as StarlingGameState).camera.pointFromLocal(mouseX,mouseY);
			trace(mouse.x,mouse.y);
			var active:ISpriteView;
			var objects:Vector.<CitrusObject> = (state as StarlingState).objects;

			for(var i:int = 1, loop:Boolean = true; i < objects.length && loop == true; i++){
				var cs:ISpriteView = objects[i] as ISpriteView;
				
				
				
				
				if(cs){
					if(new Rectangle(cs.x-cs.width/2, cs.y-cs.height/2,cs.width,cs.height).contains(mouse.x,mouse.y)){
						_selector.graphics.drawRect(cs.x-cs.width/2, cs.y-cs.height/2, cs.width,cs.height);
						active = objects[i] as ISpriteView;
						loop = false;	
					}
				}
			}
	
			state.remove(state.getObjectByName("_selector"));
			state.add(new CitrusSprite("selector",{x:0, y:0, view:_selector}));
			
//			if(active){
//				flashShape.graphics.drawCircle(mouseX, mouseY, 20);
//				//				shape.graphics.drawRect(mouseX-50, mouseY-50, mouseX+50, mouseY+50);
//				stage.addChild(flashShape);
//				
//				
//				starlingShape.graphics.drawCircle(result.x, result.y, 20);
//				//				shape.graphics.drawRect(mouseX-50, mouseY-50, mouseX+50, mouseY+50);
//				state.add(new CitrusSprite("shape",{x:result.x, y:result.y, view:starlingShape}));
//				
//			}else{
//			var pos:Vector.<Point> = new Vector.<Point>;
			
//			pos.push(new Point(mouseX, mouseY));
//			pos.push((state as StarlingState).camera.pointToLocal(new Point(mouseX, mouseY)));
//			pos.push((state as StarlingState).camera.pointFromLocal(mouseX, mouseY));
//			pos.push(stage.globalToLocal(new Point(mouseX,mouseY)));
//			pos.push(new Point(cs.x, cs.y));
//			pos.push((state as StarlingState).camera.pointToLocal(new Point(cs.x, cs.y)));
//			pos.push((state as StarlingState).camera.pointFromLocal(cs.x, cs.y));
//			pos.push(stage.globalToLocal(new Point(cs.x,cs.y)));
//			pos.push((state as StarlingGameState).camera.pointFromLocal(mouseX,mouseY));
//			for(var i:int = 0; i < pos.length;i++){
//				flashShape.graphics.beginFill(0xFF0000 ,.1);
//				starlingShape.graphics.beginFill(0xFF0000 ,.1);
//				
//				flashShape.graphics.drawCircle(pos[i].x, pos[i].y, 20);
//				flashShape.graphics.drawRect(0, 0, 50,50);
//				stage.addChild(flashShape);
//				
//				flashShape.graphics.beginFill(0x00FF00,.1);
//				starlingShape.graphics.beginFill(0x00FF00,.1);
//				
//				trace(pos[i].x,pos[i].y);
//				starlingShape.graphics.drawCircle(pos[i].x, pos[i].y, 20);
//				state.add(new CitrusSprite("shape",{x:pos[i].x, y:pos[i].y, view:starlingShape}));
////				starlingShape.graphics.clear();
//				starlingShape.graphics.drawRect(0, 0, 50,50);
//				state.add(new CitrusSprite("shape",{x:0, y:0, view:starlingShape}));
//				
//			}
				
				
//			}
			trace(active);
			
		}
		
		protected function mouseOver(event:MouseEvent):void
		{
			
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