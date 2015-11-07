package
{
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.display.InteractiveObject;
	import flash.display.Shape;
	import flash.display.Sprite;
	import flash.events.Event;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;
	import flash.events.TransformGestureEvent;
	import flash.geom.ColorTransform;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.Vector3D;
	import flash.media.Camera;
	import flash.media.Sound;
	import flash.text.TextField;
	import flash.ui.Multitouch;
	import flash.ui.MultitouchInputMode;
	import flash.utils.Timer;
	import flash.utils.getTimer;
	import flash.utils.setTimeout;
	
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Common.Math.b2Mat22;
	import Box2D.Common.Math.b2Math;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2DebugDraw;
	import Box2D.Dynamics.b2FixtureDef;
	import Box2D.Dynamics.Contacts.b2Contact;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.CitrusGroup;
	import citrus.core.starling.StarlingState;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.CitrusSprite;
	import citrus.objects.platformer.box2d.Coin;
	import citrus.objects.platformer.box2d.Enemy;
	import citrus.objects.platformer.box2d.Hero;
	import citrus.objects.platformer.box2d.Platform;
	import citrus.objects.platformer.nape.Platform;
	import citrus.physics.box2d.Box2D;
	import citrus.sounds.CitrusSound;
	import citrus.sounds.CitrusSoundInstance;
	import citrus.view.ACitrusCamera;
	import citrus.view.starlingview.StarlingCamera;
	
	import starling.display.Image;
	import starling.display.MovieClip;
	import starling.display.Quad;
	import starling.display.Sprite;
	import starling.events.Touch;
	import starling.events.TouchEvent;
	import starling.textures.Texture;
	import starling.utils.AssetManager;


	
	
	
	public class StarlingGameState extends StarlingState
	{
		private var mouseDown:Boolean = false;
		private var offset:Vector3D = new Vector3D();
		
		
		//particle list
		private var particleList:Vector.<CitrusSprite>;
		
		// "dummy" is the name of the character
		private var player:Player;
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
		private var enemyThrowList:Vector.<CitrusSprite>;
		private var timer:Timer;
		private var projectileList:Vector.<Projectile>;
		private var health:Number;
		private var text:TextField ;
		private var healthbar:flash.display.Sprite;
		private var bmp:Bitmap;
		private var text2:TextField;
		private var enemyCount:int;
		private const PPM:Number = 60;
		private var body:b2Body;
		private var sp:CitrusSprite;
		public var _box2D:Box2D;
		private var sword:Sword;
		private var projection:CitrusSprite;
		private const DASH_STRONG_TIME:Number = .35;
		private const DASH_WEAK_TIME:Number = .35;
		private var cameraOffset:Point;
		private var los:Number = 200;
		private var debug:Boolean = true;
		private var previousAngle:Number;
		private var previousMovementRange:Number;
		private var directionCounter:int;
		private var previousdx:Number;
		private var previousdy:Number;
		private var previousCoordinates:Point;
		private var previousVector:Vector3D;
		private var dragRange:Number=100;
		private var Bp:Point;
		private var A:Point;
		private var B:Point;
		private var AB:Point;
		private var BBp:Point;
		private var ABp:Point;
		private var labelA:TextField;
		private var labelB:TextField;
		private var labelBp:TextField;
		private var ABdotBBp:Point;
		private var lastTime:int;
		private var lastPosition:Point;
		private var lastX:Number;
		private var lastY:Number;
		
		public function StarlingGameState() {
			super();
		}
		
		override public function initialize():void {
			
			
			
			super.initialize();
			health = 100;
			
			// load assets, then draw screen
			loadAssets();
			color = 0xFF0000;
			
			dx = dy = 0;
			
			
			text= new TextField();
			text.text="Health: "+ health;
			_ce.stage.addChild(text);
			text.x = 50;
			text.y = 50;
			text2= new TextField();
			text2.text="Count: ???";
			_ce.stage.addChild(text2);
			text2.x = 50;
			text2.y = 100;
			
			
			
			 
			_box2D = new Box2D("box2D");
			_box2D.visible = true;
			add(_box2D);
			
			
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
			
	
			projection = new CitrusSprite("projection");
			projection.visible = false;
			
			_box2D.world.SetGravity(new b2Vec2(0,0));
			//player uses STAGE COORDINATES
			player= new Player("player", {x:100,y:200,maxSpeed:15,minSpeed:.05,zenRegen:1/5,zen:100,zenModifier:1});
			if(false){
				var rect:Shape = new Shape();
				rect.graphics.beginFill(0xFF0000);
				var radius:int = 60;
				rect.graphics.drawRect(radius,radius,radius,radius);	//does not affect global sprite pos
				
				var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
				bmpData.draw(rect);
				
				var texture:Texture = Texture.fromBitmapData(bmpData);
				var image:Image = new Image(texture);
				player.view = image;
			}
			//sword = new Sword("sword", {"player":player});
			
			add(projection);
			add(player);
			//add(sword);
			
//			box2D.debugView.debugMode(b2DebugDraw.e_shapeBit|b2DebugDraw.e_jointBit);
//			(box2D.debugView.debugDrawer as b2DebugDraw).SetFlags(b2DebugDraw.e_shapeBit | b2DebugDraw.e_jointBit);
			
//			var enemy:Enemy = new Enemy("enemy", {x:stage.stageWidth - 50, y:350, width:46, height:68, leftBound:20, rightBound:stage.stageWidth - 20});
//			add(enemy);
			
			_camera.setUp(player,null,new Point(0.5,0.5));
			//_camera.switchToTarget(hero,.5,null);
			
			_camera.bounds = new Rectangle(-10000,-10000,20000,20000);
			//_camera.parallaxMode = ACitrusCamera.PARALLAX_MODE_DEPTH;
			
			_camera.allowRotation = true;
			_camera.allowZoom = true;
			_camera.easing.setTo(.25, .25);
			_camera.rotationEasing = 1;
			_camera.zoomEasing = 1;	
			_camera.zoomFit(700, 700, true);
			_camera.boundsMode = ACitrusCamera.BOUNDS_MODE_ADVANCED;
			_camera.reset();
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
			_ce.stage.addEventListener(Event.ENTER_FRAME, enterFrame, false, 0,true);
		
			
			generateParticles();
			generateThrowingEnemy();
		}
		
	
		
		protected function throwAttack(event:TimerEvent):void
		{
			if(!projectileList)
				projectileList = new Vector.<Projectile>();
			
			
			if(enemyThrowList){
				for(var k:int = 0; k < enemyThrowList.length; k++){
					if(k%(enemyThrowList.length/5)==0){
						var enemy:CitrusSprite = enemyThrowList[k];
						var projectile:CitrusSprite = new CitrusSprite("enemy", {x: 100, y: 150, width: 1, height: 1});
						projectile.registration = "center";
						
						var enemyPoint:Point = new Point(enemy.x,enemy.y);
						var dummyPoint:Point = new Point(player.x,player.y);
						var angleTo:Number = direction(enemyPoint, dummyPoint);
						projectile.x = enemy.x;
						projectile.y = enemy.y;
						
						var rect:Shape = new Shape();
						rect.graphics.beginFill(0xFF0000);
						var radius:int = 5;
						rect.graphics.drawRect(radius,radius,radius,radius);	//does not affect global sprite pos
						
						var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
						bmpData.draw(rect);
						
						var texture:Texture = Texture.fromBitmapData(bmpData);
						var image:Image = new Image(texture);
						projectile.view = image;
						
						add(projectile);
						var projectileContainer:Projectile = new Projectile(10,angleTo,projectile);
						projectileList.push(projectileContainer);
					}
				}
			}
		}
		
		private function generateThrowingEnemy():void{
			
			timer = new Timer(500);
			timer.start();
			timer.addEventListener(TimerEvent.TIMER, throwAttack );
			
			if(!enemyThrowList)
				enemyThrowList = new Vector.<CitrusSprite>();
			var count:int = 20;
			
			while(count--){
				var enemy:CitrusSprite = new CitrusSprite("enemy", {x: 100, y: 150, width: 1, height: 1});
				enemy.registration = "center";
				
				var distance:Number = Math.random()*5+700;
				var angle:Number = Math.random()*2*Math.PI;
				
				enemy.x = player.x + distance*Math.cos(angle);
				enemy.y = player.y + distance*Math.sin(angle);
			
				var rect:Shape = new Shape();
				rect.graphics.beginFill(0xFF0000);
				var radius:int = 50;
				rect.graphics.drawRect(radius,radius,radius,radius);	//does not affect global sprite pos
				
				var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
				bmpData.draw(rect);
				
				var texture:Texture = Assets.getTexture("MonsterSprite");
				var image:Image = new Image(texture);
				enemy.view = image;
				
				add(enemy);
				enemyThrowList.push(enemy);
				
			}
			enemyCount=enemyThrowList.length;
		}
		
		private function generateParticles():void{
			speedList = new Vector.<Point>(); 
			particleList= new Vector.<CitrusSprite>();
			var count:int = 75;
			
			while(count-->0){
				
				var particle:CitrusSprite = new CitrusSprite("particle", {x: 100, y: 150, width: 1, height: 1});
				particle.registration = "center";
				add(particle);
				
				var spawn:Point = _camera.pointFromLocal(Math.random()*atmosphereRange, Math.random()*atmosphereRange);
				particle.x = spawn.x;
				particle.y = spawn.y;
				
				var circle:Shape = new Shape();
				var shade:int = Math.random()* 256;
				
				var colorTransform:ColorTransform = new ColorTransform(1,1,1,Math.random()*.3+.1,shade/4,0,shade,0);
				circle.graphics.beginFill(0x000000);
				var radius:int = Math.random()*20 + 10 + ((Math.random()>.9)? 50*Math.random():0) + ((Math.random()>.95)? 100*Math.random():0);
				circle.graphics.drawCircle(radius,radius,radius);
				
				var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
				bmpData.draw(circle,null,colorTransform);
				
				var texture:Texture = Texture.fromBitmapData(bmpData);
				var image:Image = new Image(texture);
				particle.view = image;
				
				particleList.push(particle);
				speedList.push(new Point((Math.random()-.5)*5/radius,(Math.random()-.5)*5/radius));
				
			}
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
			player.state = player.MOVE;
			player.zenModifier = .5;
			mouseDown = true;
			
			color = 0xFF0000;
			thickness = 1;
			if(line){
				if(_ce.contains(line)){
					_ce.stage.removeChild(line);
				}
			}
			
			var cFLmouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
//			offset = new Vector3D(cFLmouse.x, cFLmouse.y, getTimer(),0);
			offset = new Vector3D(_ce.mouseX, _ce.mouseY, getTimer(),0);
			cameraOffset = new Point(_camera.camPos.x,_camera.camPos.y);
			original = new Vector3D(_ce.mouseX, _ce.mouseY, getTimer(),0);
		}
		
		private function touchEnd(e:MouseEvent):void{
			
			player.zenModifier = 1;
			projection.visible = false;
			
			var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
			var _dummy:Point = new Point(player.x, player.y);
			var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
			var timeDelay:Number = (getTimer()-offset.z)/1000;
			
			if(timeDelay>DASH_STRONG_TIME){
				player.state = player.DASH_STRONG;
			}else if(timeDelay<DASH_STRONG_TIME && timeDelay>DASH_WEAK_TIME){
				player.state = player.STILL;
			}else if(timeDelay>0 && timeDelay<DASH_WEAK_TIME){
				player.state = player.DASH_WEAK;
			}
			
			var angle:Number = direction(_dummy,new Point(player.x + dx,player.y + dy));
			switch(player.state){
				case player.DASH_WEAK:
					player.zen-=10;
					Tweener.addTween(player, 
						{
							x:player.x + dx*1.35,
							y:player.y + dy*1.35,
							time: timeDelay,
							transition:"easeOut",
							overwrite:true,
							onComplete: function completed(){player.state=player.STILL;}
						});	
					break;
				case player.DASH_STRONG:
					player.zen-=15;
					Tweener.addTween(player, 
						{
							x:player.x + dx*1.35,
							y:player.y + dy*1.35,
							time: 1,
							transition:"easeOut",
							overwrite:true,
							onComplete: function completed(){player.state=player.STILL;}
						});	
					break;
				default:
					break;
			}	
			mouseDown = false;
			offset = null;
			dx = dy = 0;
		}
		
		
		private function enterFrame(e:*):void{
		
			var target:Point = new Point(
				player.x+dx,
				player.y+dy);
			if(!_camera.contains(target.x,target.y)){
				//_camera.easing = new Point(0,0);
				_camera.deadZone = new Rectangle(0,0,0,0);
				//_camera.switchToTarget(target);
			}else{
				//camera.easing = new Point(.25,.25);
				//_camera.switchToTarget(player,1);
				_camera.deadZone = new Rectangle(100,100,600,600);
			}
//			
			if(gameOver())
				return;
			
			//diagnosticPrint();
			player.updateZen();
			updateHUD();
			animateAtmosphere();
			animateEnemies();
			animateProjectiles();
				
			if(line){
				line.graphics.clear();
				if(_ce.contains(line)){
					_ce.removeChild(line);
				}
			}
			
			if(mouseDown){
				
				var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
				var _camera_pointFromLocal_offset:Point = _camera.pointFromLocal(offset.x, offset.y);
				var _dummy:Point  = new Point(player.x, player.y);
				var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
				
//				dx = (_camera_pointFromLocal_ce_mouse.x-offset.x); //+ 2*(_camera.camPos.x - cameraOffset.x);
//				dy = (_camera_pointFromLocal_ce_mouse.y-offset.y);// + 2*(_camera.camPos.y - cameraOffset.y);
				
				dx = (_ce.mouseX-offset.x); //+ 2*(_camera.camPos.x - cameraOffset.x);
				dy = (_ce.mouseY-offset.y);// + 2*(_camera.camPos.y - cameraOffset.y);
				
				var angle:Number = direction(_dummy,new Point(dx+player.x,dy+player.y));
				var timeDelay:Number = (getTimer()-offset.z)/1000;
				var displacement:Number = getDistance(new Point(0,0),new Point(dx,dy));
				displacement = Math.min(displacement, dragRange);
				//f(x) = ( 2^x- 1)/7  with domain 0 <= x <= 3 and range 0 <= y <=1
				var modfunc:Number = (Math.pow(2, displacement/dragRange*3)-1)/7 ;
				//f(x)*max + min
				var movementRange:Number = modfunc * player.maxSpeed + player.minSpeed;
				//trace( movementRange);
			
				var timeElapsed:Number = getTimer() - lastTime;
				var distX:Number = _ce.mouseX-lastX;
				var distY:Number = _ce.mouseY-lastY;
				trace(getDistance(new Point(0,0),new Point(distX,distY))/timeElapsed);
				//move if the player is trying to move
				if(displacement > 20){
					player.x+= Math.cos(angle)*movementRange;
					player.y+= Math.sin(angle)*movementRange;
				}
				if(movementRange>player.maxSpeed/2){
					
				}//83e7fbc6
				lastTime = getTimer();
				lastX = _ce.mouseX;
				lastY = _ce.mouseY;
				
				//change direction rapidly if and only if user 
				//swipes finger with very high angular 
				//acceleration AND linear accelearation
				
				if(!A ){
					A = new Point(offset.x, offset.y);
				}
				if(!B){
					B = new Point(_ce.mouseX, _ce.mouseY);
				}
				
				if(displacement>getDistance(A,B)){
					B = new Point(_ce.mouseX, _ce.mouseY);
				}
				
				if(!Bp)
					Bp = new Point(_ce.mouseX, _ce.mouseY);
				
				if(color!=0x000000)
					color -= 0x0F0000;
				
				if(thickness<10)
					thickness+=.2;
				
				if(!line)
					line = new Shape();
				line.graphics.clear();
				line.graphics.lineStyle(thickness, color, 1,true,null,"round",null,15);
								line.graphics.moveTo(offset.x, offset.y ); 
								line.graphics.lineTo(displacement*Math.cos(angle) + offset.x  , displacement*Math.sin(angle) + offset.y); 
				
//				line.graphics.moveTo(A.x, A.y); 
				//RED IS AB
//				line.graphics.lineStyle(thickness, 0xFF0000);
//				line.graphics.lineTo(B.x, B.y); 
				//GREEN IS BBp
				//line.graphics.lineStyle(thickness, 0x00FF00);
//				line.graphics.lineTo(Bp.x, Bp.y); 
				//BLUE IS ABp
//				line.graphics.lineStyle(thickness, 0x0000FF);
//				line.graphics.lineTo(A.x, A.y); 
//				_ce.addChild(line);
				
				if(!labelA){
					labelA = new TextField();
					labelB = new TextField();
					labelBp = new TextField();
					labelA.text = "A";
					labelB.text = "B";
					labelBp.text = "B'";
					_ce.addChild(labelA);
					_ce.addChild(labelB);
					_ce.addChild(labelBp);
				}
				
				_ce.removeChild(labelA);
				_ce.removeChild(labelB);
				_ce.removeChild(labelBp);
				_ce.addChild(labelA);
				_ce.addChild(labelB);
				_ce.addChild(labelBp);
				
				labelA.x = A.x; labelA.y = A.y;
				labelB.x = B.x; labelB.y = B.y;
				labelBp.x = Bp.x; labelBp.y = Bp.y;
				
				if(A && B && Bp){
					AB = new Point(B.x-A.x,B.y-A.y);
					ABp = new Point(Bp.x-A.x,Bp.y-A.y);
					BBp =  new Point(Bp.x-A.x,Bp.y-A.y);
					
					var dot:Number = (B.x - A.x)*(Bp.x - B.x) + (B.y-A.y)*(Bp.y - B.y);
//					trace("AB dot BBp: " + dot);
					//trace("AB dot BBp : <" + ABdotBBp.x +", "+ ABdotBBp.y + ">");
				}
				
				if(getDistance(A,new Point(_ce.mouseX,_ce.mouseY))>=getDistance(A,B))
					Bp = new Point(_ce.mouseX, _ce.mouseY);
				
				
				
				if(getDistance(A,Bp)>=getDistance(B,Bp)){
					Bp = new Point(_ce.mouseX, _ce.mouseY);
				}else{
					trace("done!");
					//offset.x = B.x;
					//offset.y = B.y;
					A.x = B.x;
					A.y = B.y;
					A = null;
					B = null;
				}
				
				
//				
//					offset.x += dx;
//					offset.y += dy;
//					Bp = new Point(_ce.mouseX, _ce.mouseY);
//				}
//				
				
				
			
//				var reset:Boolean = false;
//				var radTolerance:Number = 75*Math.PI/180;
//				var currentVector = new Vector3D(_ce.mouseX, _ce.mouseY,getTimer(),angle);
//				if(previousVector){
//					var speed:Number = getDistance(
//						new Point(currentVector.x,currentVector.y),
//						new Point(previousVector.x,previousVector.y));
//						//(currentVector.z-previousVector.z);
////					if(speed*modfunc>2)
////						trace(speed);
//					trace("speed: " + speed*3);
//					trace("deg: " + angle*180/Math.PI + " and last deg: " + previousAngle*180/Math.PI);
////					trace(angle);
////					trace(previousAngle);
//					if(angle && previousAngle){
//						if(!(previousAngle - radTolerance < angle && angle < previousAngle + radTolerance))
//								if(speed*3>1*modfunc+1)
//									reset = true;
//					}else{
//						previousAngle = angle;
//					}
//				}
//				previousVector = currentVector;
//				
//				if(reset && player.state == player.STILL){
//					trace("reset!");
//				//	previousAngle = null;
//					offset.x += dx - displacement*Math.cos(-angle);
//					offset.y += dy - displacement*Math.sin(-angle);
//					previousAngle = null;
//					previousVector = null;
//				}
//				
//				if(previousAngle - radTolerance < angle && angle < previousAngle + radTolerance){
//						player.x+= Math.cos(angle)*movementRange;
//						player.y+= Math.sin(angle)*movementRange;
//						previousMovementRange = movementRange;
//				}else if(angle && previousMovementRange){
//						player.x+= Math.cos(angle)*movementRange;
//						player.y+= Math.sin(angle)*movementRange;
//						offset.x += dx ;
//						offset.y += dy ;
//				}
				
				
//				previousCoordinates = new Point(_ce.mouseX, _ce.mouseY);
				previousdx = dx;
				previousdy = dy;
				
				player.rotation= angle*180/Math.PI;	
				projection.rotation = angle*180/Math.PI;
				projection.x = _dummy.x+dx;
				projection.y = _dummy.y+dy;
				
				if(timeDelay>DASH_STRONG_TIME){
					projection.view = player.DASH_STRONG_IMAGE;
					projection.visible = true;
				}else if(timeDelay>DASH_WEAK_TIME){
					projection.view = player.STILL_IMAGE;
					projection.visible = false;
				}else if(timeDelay>0){
					projection.view = player.DASH_WEAK_IMAGE;
					projection.visible = true;
				}
				
			}else{
				A = B = Bp = null;
			}
		}
		
		private function diagnosticPrint():void
		{
			var p:Point;

			trace("\n\n\n");
			
			p = new Point(_ce.mouseX,_ce.mouseY);
			trace("\nMouse Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointToLocal(p);
			trace("cTL Mouse Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointFromLocal(_ce.mouseX,_ce.mouseY);
			trace("cFL Mouse Position: (" + p.x + ", " + p.y + ")");
			
			p = new Point(player.x,player.y);
			trace("\nPlayer Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointToLocal(p);
			trace("cTL Player Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointFromLocal(player.x,player.y);
			trace("cFL Player Position: (" + p.x + ", " + p.y + ")");
			
			p = new Point(_camera.center.x,_camera.center.y);
			trace("\nCamera Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointToLocal(p);
			trace("cTL Camera Position: (" + p.x + ", " + p.y + ")");
			p = _camera.pointFromLocal(_camera.center.x,_camera.center.y);
			trace("cFL Camera Position: (" + p.x + ", " + p.y + ")");
			
			//cFL(stage) == ce
			//cTL(ce) == stage
			//cTL(stage) == cTL(stage)
			//cFL(stage) == cCL(stage)
		}
		
		private function updateHUD():void
		{
			text.text = "Health: " + player.zen;
			text2.text = "Count: " + enemyCount;
			
		}
		
		private function animateProjectiles():void
		{
			if(projectileList){
				for(var m:int = 0; m< projectileList.length;m++){
					var projectile:Projectile = projectileList[m];
					
					//check if proj hit player
					if(player.x<=projectile.citrusSprite.x && 
						player.x+player.width>=projectile.citrusSprite.x &&
						player.y<=projectile.citrusSprite.y && 
						player.y+player.height>=projectile.citrusSprite.y){
						player.zen-=15;
						remove(projectile.citrusSprite);
						projectileList.splice(m,1);
						projectile=null;
					}
					//animate projectile if it is on screen
					else if(camera.contains(projectile.citrusSprite.x,projectile.citrusSprite.y)){
						projectile.citrusSprite.x += projectile.speed*Math.cos(projectile.angle);
						projectile.citrusSprite.y += projectile.speed*Math.sin(projectile.angle);
						projectile.citrusSprite.rotation += 20;
					}
					//projectile is not on screen, kill it
					else{
						remove(projectile.citrusSprite);
						projectileList.splice(m,1);
						projectile=null;
					}
				}
			}
		}
		
		private function animateEnemies():void
		{
			if(enemyThrowList){
				
				//update the count
				enemyCount = enemyThrowList.length
				
				//update enemies logic
				for(var k:int = 0; k < enemyThrowList.length; k++){
					var speed:Number = 10;
					var acceleration:Number = 2;
					var angularSpeed:Number = 2/180*Math.PI;
					var sign:Number = 1;
					if(k%2==0)
						sign*=-1;
					var enemy:CitrusSprite = enemyThrowList[k];
					var enemyPoint:Point = new Point(enemy.x,enemy.y);
					var dummyPoint:Point = new Point(player.x,player.y);
					var angleTo:Number = direction(enemyPoint, dummyPoint);
					var angleFrom:Number = direction(dummyPoint, enemyPoint);
					var distance:Number = getDistance(dummyPoint,enemyPoint);
					var movePoint:Point = camera.pointFromLocal(enemy.x,enemy.y);
					var dummyPointLocal:Point = camera.pointFromLocal(player.x,player.y);
					var inner:Number = 100;
					var outer:Number = 500;
					
					//if the player is close enough to kill
					if(player.x-player.width<=enemy.x + enemy.width && 
						player.x+player.width>=enemy.x - enemy.width &&
						player.y-player.height<=enemy.y + enemy.height && 
						player.y+player.height>=enemy.y - enemy.height){
						
						remove(enemy);
						enemyThrowList.splice(k,1);
						enemy.destroy();
						enemy=null;
						continue;
					}
					
					//enemy will always try to face hero
					//skullbabies are silly though, will sometimes do flips for fun
					enemy.rotation = 180/Math.PI*Math.tan(angleTo);
					
					//enemy is within firing range, will circulate target
					if(inner <= distance && distance <=outer){
						angleFrom+= angularSpeed*sign;
						enemy.x = player.x + distance*Math.cos(angleFrom);
						enemy.y = player.y + distance*Math.sin(angleFrom);
						continue;
					}
					
					//enemy must close distance before firing
					if(distance>outer ){
						var before:Point = new Point(
							player.x + distance*Math.cos(angleFrom),
							player.y + distance*Math.sin(angleFrom));
						angularSpeed = speed/(distance-outer+speed);
						angleFrom+= angularSpeed*sign;
						var after:Point = new Point(
							player.x + distance*Math.cos(angleFrom),
							player.y + distance*Math.sin(angleFrom));
						enemy.x += speed*Math.cos(angleTo) + (after.x - before.x);
						enemy.y += speed*Math.sin(angleTo) + (after.y - before.y);
						continue;
						
						//hero too close to enemy, enemy must dodge
					}if(distance<inner){
						enemy.x -= 2*speed*Math.cos(angleTo);
						enemy.y -= 2*speed*Math.sin(angleTo);
						continue;
					}
					
				}
			}
			
		}
		
		private function animateAtmosphere():void
		{
			if(particleList){
				for(var j:int = 0; j< particleList.length;j++){
					var particle:CitrusSprite = particleList[j] as CitrusSprite;
					if(getDistance(camera.pointFromLocal(player.x,player.y), camera.pointFromLocal(particle.x,particle.y))>atmosphereRange*.75){
						particle.view.alpha = 0;
						Tweener.addTween(particle.view, {alpha:Math.random()*.3+.1, time:(Math.random()>.8
						)?.1:Math.random()*3+3});
						var respawn:Point = camera.pointFromLocal(Math.random()*atmosphereRange+750*Math.cos(player.rotation), Math.random()*atmosphereRange+750*Math.sin(player.rotation));
						particle.x = respawn.x;
						particle.y = respawn.y;
						
					}
					particle.x += speedList[j].x;
					particle.y += speedList[j].y;
				}
			}
			
		}
		
		private function gameOver():Boolean
		{
			if(player.zen<0 && !debug){
				text.text="DIE!";
				text.scaleX = 50;
				text.scaleY = 20;
				return true;
			}
			
			if(enemyCount==0){
				text2.text="WIN!";
				text2.scaleX = 50;
				text2.scaleY = 20;
				return true;
			}
			
			return false;
		}
		
		private function min(a:Number, b:Number):Number
		{
			if(a<=b)
				return a;
			else 
				return b;
		}
		
		private function max(a:Number, b:Number):Number{
			if(a>=b)
				return a;
			else 
				return b;
		}
	
		private function direction (v1:Point, v2:Point):Number
		{
			var dX:Number = v2.x - v1.x;
			var dY:Number = v2.y - v1.y;
			return Math.atan2(dY,dX);//*180/Math.PI;
		}
		
		private function getDistance (v1:Point, v2:Point):Number
		{
			var dX:Number = v2.x - v1.x;
			var dY:Number = v2.y - v1.y;
			return Math.sqrt(dX*dX+dY*dY);
		}

	}
}