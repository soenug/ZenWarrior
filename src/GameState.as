package
{
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.display.Sprite;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;
	import flash.geom.ColorTransform;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.Vector3D;
	import flash.text.TextField;
	import flash.utils.Timer;
	import flash.utils.getTimer;
	
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.starling.StarlingState;
	import citrus.objects.CitrusSprite;
	import citrus.physics.box2d.Box2D;
	import citrus.view.ACitrusCamera;
	import citrus.view.starlingview.StarlingArt;
	import citrus.view.starlingview.StarlingCamera;
	
	import starling.display.Image;
	import starling.events.Event;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.textures.Texture;
	import starling.utils.AssetManager;
	//	import starling.events.
	
	public class GameState extends StarlingState
	{
		private var assets:AssetManager;
		private var mainMenuImage:Image;
		
		public function GameState() {
			super();
		}
		
		override public function initialize():void {
			
			super.initialize();
			
			// load assets, then draw screen
			loadAssets();
		
			
		}
		
		
		private function loadAssets():void {
			assets = new AssetManager();
			assets.verbose = true;
			assets.enqueue(Assets);
			assets.loadQueue(function(ratio:Number):void
			{
				trace("Loading assets, progress:", ratio);
				
				if (ratio == 1.0)
					// add game elements
					drawScreen();
			});
		}
		
		private function drawScreen():void
		{
			mainMenuImage = new Image(Assets.getTexture("MenuBg"));
			addChild(mainMenuImage);
			trace("width is: ", _ce.stage.width, " height is: ", _ce.stage.height);
			
			view.camera.enabled = true;
			view.camera.setUp(mainMenuImage,null,new Point(300,50));
			view.camera.bounds = new Rectangle(-10000,-10000,20000,20000);
			view.camera.allowZoom = true;
			view.camera.easing.setTo(.25, .25);
			view.camera.rotationEasing = 1;
			view.camera.zoomEasing = 1;	
			view.camera.zoomFit(mainMenuImage.width, mainMenuImage.height, true);
			view.camera.reset();
			
		}
		
		
		
		private function enterFrame(e:*):void{
			
		
		}

	}
}
	