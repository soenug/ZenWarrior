package
{
	import flash.events.Event;
	import flash.utils.getDefinitionByName;
	import flash.utils.getQualifiedClassName;
	
	import citrus.core.CitrusObject;
	import citrus.core.State;
	import citrus.core.starling.StarlingState;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	
	import org.osflash.signals.Signal;
	
	import starling.core.Starling;
	import starling.display.Image;
	import starling.textures.Texture;
	
	public class ALevel extends StarlingState {
		
		public var lvlEnded:Signal;
		public var restartLevel:Signal;
		protected var _level:Object;
		private var objectsUsed:Vector.<Class>;
		
		public function ALevel(level:Object = null) {
			super();
			
			//this is a disgusting workaround
			//that allows the constructor
			//to be passed instances of this class
			//eg new ALevel(new ALevel(Level1));
			//is valid due to this if loop
			if(level is ALevel){
				trace("ALevel",getQualifiedClassName(level));
				_level = Class(getDefinitionByName(getQualifiedClassName(level)));
			}else{
				trace("Else",getQualifiedClassName(level));
				_level = level;
			}
			
			lvlEnded = new Signal();
			restartLevel = new Signal();
			
			//this should not be used, our levels are not stored this way
			// Useful for not forgetting to import object from the Level Editor
			objectsUsed = new Vector.<Class>;
//			_stage3D.addEventListener(Event.CONTEXT3D_CREATE, onContextCreated);
//			addEventListener(flash.events.Event.CONTEXT3D_CREATE, onContextCreated);
		}
		
		
		public function doStuff():void
		{
			trace("context created for",getQualifiedClassName(this));
			trace(objects);

			for each(var obj:Object in objects){
				trace(obj);
				obj.view = new Image( Texture.fromBitmapData(obj.bmpData));
			}
		}
		
		
		override public function initialize():void {
			
			//does the level exist
			if(!_level)
				return;
			
			super.initialize();
			
			var box2d:Box2D = new Box2D("Box2D");
			add(box2d);
			
			var JSONData:String = Assets.getJSON(_level);
			objectsUsed.push( Ground );
			
			trace("JSON",this,JSONData.length);
			
			var vRubeObjects:Vector.<IRubeObject> = ObjectMakerStarling2.FromRUBE( 
				JSONData,
				objectsUsed);	
			
		}
		
//		override public function update(timeDelta:Number):void {
//			for each(var obj:CitrusObject in objects){
//				obj.update(timeDelta);
//			}
//		}
	}
}
