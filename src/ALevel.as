package
{
	import flash.utils.getDefinitionByName;
	import flash.utils.getQualifiedClassName;
	
	import citrus.core.State;
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	
	import org.osflash.signals.Signal;
	
	import starling.display.MovieClip;
	
	public class ALevel extends State {
		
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
			if(level is Class){
				trace("Class",getQualifiedClassName(level));
				_level = level;
			}else if(level is ALevel){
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
		}
		
		override public function initialize():void {
			super.initialize();
			
			var box2d:Box2D = new Box2D("Box2D");
			add(box2d);
			
//			if(_level is ALevel){
//				trace("ALevel",getQualifiedClassName(level));
//				_level = Class(getDefinitionByName(getQualifiedClassName(level)));
//			}else{
//				trace("Else",getQualifiedClassName(level));
//				_level = level;
//			}
			var JSONData:String = Assets.getJSON(_level);
			trace("JSON",JSONData);
			objectsUsed.push( Ground );
			
			var vRubeObjects:Vector.<IRubeObject> = ObjectMakerStarling2.FromRUBE( 
				JSONData,
				objectsUsed,
				_ce as StarlingCitrusEngine);
			
		}
	}
}
