package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.geom.ColorTransform;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.Vector3D;
	import flash.media.Camera;
	import flash.media.Sound;
	import flash.utils.getTimer;
	
	import Box2D.Dynamics.Contacts.b2Contact;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.starling.StarlingState;
	import citrus.objects.CitrusSprite;
	import citrus.objects.platformer.box2d.Coin;
	import citrus.objects.platformer.box2d.Enemy;
	import citrus.objects.platformer.box2d.Hero;
	import citrus.objects.platformer.box2d.Platform;
	import citrus.physics.box2d.Box2D;
	import citrus.sounds.CitrusSound;
	import citrus.sounds.CitrusSoundInstance;
	import citrus.view.ACitrusCamera;
	import citrus.view.starlingview.StarlingCamera;
	
	import starling.display.Image;
	import starling.display.MovieClip;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.text.TextField;
	import starling.textures.Texture;
	import starling.utils.AssetManager;

	
	
	
	public class StarlingGameState extends StarlingState
	{
		private var mouseDown:Boolean = false;
		private var offset:Vector3D;
		
		
		//particle list
		private var particleList:Vector.<CitrusSprite>;
		
		// "dummy" is the name of the character
		private var dummy:CitrusSprite;
		private var dummyImage:Image;
		
		
		//protected var camTarget:Point = new Point();
		protected var _camera:StarlingCamera;
		private var assets:AssetManager;
		private var touch:Touch;
		private var touchX:Number;
		private var touchY:Number;
		private var line:Shape;
		private var color:Number;
		private var factor:Number = 0.75;
		private var dy:Number;
		private var dx:Number;
		private var original:Vector3D;
		private var thickness:Number = 1;
		private var particleAlpha:Number = .10;
		private var speedList:Object;
		private var atmosphereRange:Number = 1150;
		
		public function StarlingGameState() {
			super();
		}
		
		override public function initialize():void {
			super.initialize();
			
			// load assets, then draw screen
			loadAssets();
			color = 0xFF0000;
			
			var box2D:Box2D = new Box2D("box2D");
			box2D.visible = true;
			add(box2D);
			
			view.camera.enabled = true;
			_camera = view.camera as StarlingCamera; // a reference for future use
			
//			add(new Platform("bottom", {x:stage.stageWidth / 2, y:stage.stageHeight, width:stage.stageWidth}));
//			add(new Platform("cloud", {x:250, y:250, width:170, oneWay:true}));
//			
//			var coin:Coin = new Coin("coin", {x:360, y:200});
//			add(coin);
//			
//			var hero:Hero = new Hero("hero", {x:100, y:350, width:60, height:135});
//			add(hero);
			
			dummy = new CitrusSprite("dummy", {x: 100, y: 200, width: 40, height: 40});
			dummy.registration = "center";
			dummyImage = new Image(Assets.getTexture("DummySprite"));
			dummy.view = dummyImage;
			add(dummy);
			
			
				
			
//			var enemy:Enemy = new Enemy("enemy", {x:stage.stageWidth - 50, y:350, width:46, height:68, leftBound:20, rightBound:stage.stageWidth - 20});
//			add(enemy);
			
			_camera.setUp(dummy,null,new Point(0.5,0.5));
			
			_camera.bounds = new Rectangle(-10000,-10000,20000,20000);
			//_camera.parallaxMode = ACitrusCamera.PARALLAX_MODE_DEPTH;
			_camera.allowRotation = true;
			_camera.allowZoom = true;
			_camera.easing.setTo(.25, .25);
			_camera.rotationEasing = 1;
			_camera.zoomEasing = 1;	
			_camera.zoomFit(700, 700, true);
			_camera.boundsMode = ACitrusCamera.BOUNDS_MODE_ADVANCED;
			_camera.deadZone = new Rectangle(100,100,600,600);
			_camera.reset();
			//var coin:Coin = new Coin("coin", {x:360, y:200, view:"levels/SoundPatchDemo/jewel.png"});
//		
//			coin.onBeginContact.add(coinTouched);
//			hero.onGiveDamage.add(heroAttack);
//			hero.onTakeDamage.add(heroHurt);
//			
			_ce.stage.addEventListener(MouseEvent.MOUSE_DOWN, touchStart);
			_ce.stage.addEventListener(MouseEvent.MOUSE_UP, touchEnd);
			_ce.stage.addEventListener(Event.ENTER_FRAME, enterFrame);
			
			init();
			
			
			generateParticles();
		}
		
		private function generateParticles():void{
			speedList = new Vector.<Point>(); 
			particleList= new Vector.<CitrusSprite>();
			var count:int = 75;
			while(count-->0){
				//var particleImage:Image = new Image(Assets.getTexture("ParticleSprite"));
				var particle:CitrusSprite = new CitrusSprite("particle", {x: 100, y: 150, width: 1, height: 1});
				particle.registration = "center";
				//particle.view = 
				add(particle);
				
				//double atmosphere range for first spawn to avoid too crowded atmosphere
				var spawn:Point = camera.pointFromLocal(Math.random()*atmosphereRange, Math.random()*atmosphereRange);
				particle.x = spawn.x;
				particle.y = spawn.y;
				
				var circle:Shape = new Shape();
				var shade:int = Math.random()* 256;
				trace("shade " + shade);
				var colorTransform:ColorTransform = new ColorTransform(1,1,1,Math.random()*.3+.1,shade,shade,shade,0);
				circle.graphics.beginFill(0x000000);
				var radius:int = Math.random()*20 + 10 + ((Math.random()>.9)? 50*Math.random():0) + ((Math.random()>.95)? 100*Math.random():0);
				circle.graphics.drawCircle(radius,radius,radius);
				
				var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
				bmpData.draw(circle,null,colorTransform);
				
				var texture:Texture = Texture.fromBitmapData(bmpData);
				var image:Image = new Image(texture);
				particle.view = image;
				//particle.view.alpha = 1;//Math.random()*particleAlpha;
				
				//particle.parallaxX = size*2;
				//particle.parallaxY = size*2;
				
				particleList.push(particle);
				speedList.push(new Point((Math.random()-.5)*5/radius,(Math.random()-.5)*5/radius));
				
			}
		}
		
		private function coinTouched(contact:b2Contact):void {
			trace('coin touched by an object');
		}
		
		private function heroHurt():void {
			_ce.sound.playSound("Hurt");
		}
		
		private function heroAttack():void {
			_ce.sound.playSound("Kill");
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
			// TODO Auto Generated method stub
			
		}
		
		private function touchStart(e:MouseEvent):void{
			mouseDown = true;
			color = 0xFF0000;
			thickness = 1;
			if(line){
				if(_ce.contains(line)){
					_ce.stage.removeChild(line);
				}
			}
			var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
			offset = new Vector3D(_camera_pointFromLocal_ce_mouse.x, _camera_pointFromLocal_ce_mouse.y, getTimer(),0);
			original = new Vector3D(_ce.mouseX, _ce.mouseY, getTimer(),0);
		}
		
		private function touchEnd(e:MouseEvent):void{
			
			var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
			var _dummy:Point = new Point(dummy.x, dummy.y);
			var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
			
			var timeDelay:Number = (getTimer()-offset.z)/600;
	
			//don't let the player go too slow
			if(timeDelay>1.5)
				timeDelay=1.5;
			
			if(offset!=null){
				if(mouseDown){
					var angle:Number = direction(_dummy,new Point(dummy.x + dx,dummy.y + dy));
					trace(angle);
					Tweener.addTween(dummy, 
						{
							x:dummy.x + dx*1.5,
							y:dummy.y + dy*1.5,
							time: timeDelay,
							transition:"easeOut",
							overwrite:true
						});	
				}
			}
			mouseDown = false;
			offset = null;
			dx = dy = 0;
		}
		
		private function onTouch(event:TouchEvent):void
		{
			touch = event.getTouch(stage);
			
			touchX = touch.globalX;
			touchY = touch.globalY;
		}
		
		
		private function enterFrame(e:*):void{
		if(particleList){
			for(var j:int = 0; j< particleList.length;j++){
				var particle:CitrusSprite = particleList[j] as CitrusSprite;
				if(distance(camera.pointFromLocal(dummy.x,dummy.y), camera.pointFromLocal(particle.x,particle.y))>atmosphereRange*.75){
					particle.view.alpha = 0;
					Tweener.addTween(particle.view, {alpha:Math.random()*.3+.1, time:(Math.random()>.8)?.1:Math.random()*3+3});
					var respawn:Point = camera.pointFromLocal(Math.random()*atmosphereRange+750*Math.cos(dummy.rotation), Math.random()*atmosphereRange+750*Math.sin(dummy.rotation));
					particle.x = respawn.x;
					particle.y = respawn.y;
					trace(respawn);
				}
				particle.x += speedList[j].x;
				particle.y += speedList[j].y;
			}
		}
		
		//TODO DELETE THIS
//			if(offset!=null){
//					Tweener.addTween(dummy, 
//						{
//							x:dummy.x + dx,
//							y:dummy.y + dy,
//							time: (getTimer()-offset.z)/500,
//							transition:"linear",
//							overwrite:true
//						});	
//			}
		//TODO TILL HERE
			
			if(line){
				line.graphics.clear();
				if(_ce.contains(line)){
					_ce.removeChild(line);
				}
			}
			if(mouseDown){
				var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
				var _camera_pointFromLocal_offset:Point = _camera.pointFromLocal(offset.x, offset.y);
				var _dummy:Point  = new Point(dummy.x, dummy.y);
				var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
				
				
				dx = (_camera_pointFromLocal_ce_mouse.x-offset.x);
				dy = (_camera_pointFromLocal_ce_mouse.y-offset.y);
				
				dummy.rotation= direction(_dummy,new Point(dx+dummy.x,dy+dummy.y));
				
				dx*=10; dy*=10;
				
				if(dx<0)
					dx = -1*Math.pow(-dx,factor);
				else
					dx = 1*Math.pow(dx,factor);
				
				if(dy<0)
					dy = -1*Math.pow(-dy,factor);
				else
					dy = 1*Math.pow(dy,factor);
				
				if(color!=0x000000)
					color -= 0x0F0000;
				
				if(thickness<10)
					thickness+=.2;
				
				
				if(!line)
					line = new Shape();
				line.graphics.clear();
				line.graphics.lineStyle(thickness, color, 1,true,null,"round",null,15);
				line.graphics.moveTo(original.x, original.y ); 
				line.graphics.lineTo( _ce.mouseX , _ce.mouseY); 
				_ce.addChild(line);
				
			}
		}
		
		private function init():void{
			
			//_ce.stage.addEventListener(Event.ENTER_FRAME,update);//loop
		}
		
		//dummy shapes, not important
		private function getRandomShape():Shape{
			var s:Shape = new Shape();
			var np:int = (int)(3+Math.random()*9);//random points
			var ai:Number = Math.PI / (np * .5);//angle increment
			s.graphics.lineStyle(1+Math.random() * 7);
			for(var i:int = 0 ; i <= np; i++) {
				var a:Number = ai*i;
				var r:Number = 20+Math.random() * 10 - Math.random() * 10;
				var x:Number = Math.cos(a) * r;
				var y:Number = Math.sin(a) * r;
				if(i == 0) s.graphics.moveTo(x,y);
				s.graphics.lineTo(x,y);
			}
			s.x = Math.random() * 1000;
			s.y = Math.random() * 1000;
			return s;
		}
		
		private function direction (v1:Point, v2:Point):Number
		{
			var dx:Number = v2.x - v1.x;
			var dy:Number = v2.y - v1.y;
			return Math.atan2(dy,dx)*180/Math.PI;
		}
		
		private function distance (v1:Point, v2:Point):Number
		{
			var dx:Number = v2.x - v1.x;
			var dy:Number = v2.y - v1.y;
			return Math.sqrt(dx*dx+dy*dy);
		}
	}
}