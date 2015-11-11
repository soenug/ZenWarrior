package
{
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.events.MouseEvent;
	import flash.events.TimerEvent;
	import flash.geom.ColorTransform;
	import flash.geom.Point;
	import flash.geom.Rectangle;
	import flash.geom.Vector3D;
	import flash.system.Capabilities;
	import flash.text.TextField;
	import flash.utils.Timer;
	import flash.utils.getTimer;
	
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2FilterData;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.core.starling.StarlingState;
	import citrus.objects.CitrusSprite;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	import citrus.view.ACitrusCamera;
	import citrus.view.starlingview.StarlingArt;
	import citrus.view.starlingview.StarlingCamera;
	
	import starling.display.Image;
	import starling.events.Event;
	import starling.textures.Texture;
	import starling.utils.AssetManager;

//	import starling.events.

	public class StarlingGameState extends StarlingState
	{
		private var mouseDown:Boolean = false;
		private var offset:Vector3D = new Vector3D();
		
		//entity lists
		private var particleList:Vector.<CitrusSprite>;
		private var enemyThrowList:Vector.<Skullbaby>;
		private var shadowThrowList:Vector.<Skullbaby>;
		private var projectileList:Vector.<Bullet>;
		
		// "player" is the name of the character
		private var _controlsEnabled:Boolean = true;
		private var player:Player;
		private var _totem:Point;
		private var lastAngles:Vector.<Number> = new Vector.<Number>();
		protected var _camera:StarlingCamera;
		private var assets:AssetManager;
		private var line:Shape;
		private var dy:Number=0;
		private var dx:Number=0;
		private var speedList:Object;
		private var atmosphereRange:Number = 700;
		private var timer:Timer;
		private var text:TextField ;
		private var text2:TextField;
		public var _box2D:Box2D;
		private var projection:CitrusSprite;
		private var xyGhost:CitrusSprite;
		private const DASH_WEAK_TIME:Number = .36;
		private const DASH_STRONG_TIME:Number = DASH_WEAK_TIME;
		private var cheat:Boolean = false;
		private var dragRange:Number = 200;
		private var previousDisplacement:Number;
		private var displacement:Number;
		private var zenBar:Shape;
		private var invincible:Boolean = false;
		private var disableRecoil:Boolean;
		private var wall:Wall;
		//heuristically determined to be accurate up to 50,000 pixels
		private var PPM:Number = 1+ 1*.8+ 1/4*.1 + 1/32*.1 + 1/256*.1 + 1/512*.1;
		//heutistically determined to be relatively precise up to 30,000 pixels
		private var speedConverter:Number = 1 + 1/2*.6 + 1/4*.1 + 1/16*.1 + 1/32*.1;
		
		public function StarlingGameState() {
			super();
		}
		
		override public function initialize():void {
		
			super.initialize();
			
			totem = new Point();
			
			// load assets, then draw screen
			loadAssets();
			
			 //create the physics
			_box2D = new Box2D("box2D");
			add(_box2D);
			_box2D.world.SetGravity(new b2Vec2(0,0));
			_box2D.world.SetContactListener(new GameContactListener());
			_box2D.visible = false;
		
			//generate RUBE level
			var JSONData:String = Assets.getJSON("Ground");
			
			var vCustomClass:Vector.<Class> = new Vector.<Class>();
			vCustomClass.push( Ground );
			
			trace(JSONData.length);
			
			var vRubeObjects:Vector.<IRubeObject> = ObjectMakerStarling2.FromRUBE( 
				JSONData,
				vCustomClass,
				_ce as StarlingCitrusEngine);
			
			
			//player uses STAGE COORDINATES
			player= new Player(Assets.HERO, {x:-375,y:50,maxSpeed:10,minSpeed:1,healthRegen:1/5,healing:1,currentSpeed:100,maxHealth:1000});
			add(player);
			player.rotation = 135;
			
			//add player projection
			projection = new CitrusSprite("projection");
			projection.registration = "center";
			projection.visible = false;
			projection.view = new Image(Assets.getAtlas().getTexture(Assets.GHOST_DASH+"0000"));
			add(projection);
			
			xyGhost = new CitrusSprite("projection", {x:-375,y:50});
			xyGhost.registration = "center";
			xyGhost.view = new Image(Assets.getAtlas().getTexture(Assets.HERO_IDLE+"0000"));
			xyGhost.visible = false;
			add(xyGhost);
			
			
			//ADD GRAPHICS
			//init zenbar
			if(!zenBar){
				zenBar = new Shape();
				_ce.addChild(zenBar);	
			}
			
			//init line
			if(!line){
				line = new Shape();
				_ce.addChild(line);
			}
			
			//init camera
			var s:Number = 2;
			var w:Number = Capabilities.screenResolutionX;
			var h:Number = Capabilities.screenResolutionY;
			atmosphereRange = Math.sqrt(w*w+h*h);
			var o:Number = 1/5;
			view.camera.enabled = true;
			_camera = view.camera as StarlingCamera; // a reference for future use
			_camera.setUp(player,null,new Point(0.5,0.5));
			_camera.bounds = new Rectangle(-10000,-10000,20000,20000);
			_camera.allowRotation = true;
			_camera.allowZoom = true;
			_camera.easing.setTo(.05, .05);
			_camera.rotationEasing = 1;
			_camera.zoomEasing = 1;	
			_camera.zoomFit(w,h, true);
			_camera.boundsMode = ACitrusCamera.BOUNDS_MODE_ADVANCED;
			_camera.parallaxMode = ACitrusCamera.PARALLAX_MODE_DEPTH;
			_camera.reset();
			//_camera.deadZone = new Rectangle(0,0,w*.20,h*.20);
			_camera.reset();
		
			//add some event listeners
			_ce.stage.addEventListener(MouseEvent.MOUSE_DOWN, touchStart);
			_ce.stage.addEventListener(MouseEvent.MOUSE_UP, touchEnd);
			_ce.stage.addEventListener(Event.ENTER_FRAME, enterFrame, false, 0,true);
			
			//set up looping animations
			StarlingArt.setLoopAnimations(Assets.getAnimation("loop"));
			
			//add some things to stage
			generateParticles();
			generateThrowingEnemy();
			
			//cheat on or cheat off
			addCheatSettings();
			
		
			
			var ground:Ground            = getObjectByName( "ground" ) as Ground;	
//			var heroAnim:AnimationSequence = new AnimationSequence( Assets.getAtlas(),
//				[], 
//				"idle", 60, false);
//			trace(ground);
//			ground.view                     = 
//				Assets.getTexture(Assets.GROUND);
//			var shape:b2Shape = ground.body.GetFixtureList().GetShape().Copy();
	
//			while(this.numChildren <  this.objects.length);
//			var swap:Number = 0;
//			for(var index:Number = 1; index < this.objects.length; index++){
//				trace(objects[index]);
//				if(objects[index] is Ground){
//					swap++;
//				}else{
//					this.swapChildrenAt(index,swap);
//				}
//			}
			
//			
			trace(ground.body.GetFixtureList().GetAABB().upperBound.x - ground.body.GetFixtureList().GetAABB().lowerBound.x);
			trace(ground.body.GetFixtureList().GetAABB().upperBound.y - ground.body.GetFixtureList().GetAABB().lowerBound.y);
			trace(ground.width, " ", ground.height);
		}
		
		//contains a list of optional cheat vars
		private function addCheatSettings():void
		{	
			if(!cheat)
				return;
			
			//debug options:
			//fun stuff
			disableRecoil = true;
			player.healthRegen = 1;
			invincible = false;
			//player.currentHealth = player.maxHealth = 100;
			 
			
			if(cheat){
				//boring stuff
//				text= new TextField();
//				text.textColor = 0xFFFFFF;
//				text.text=Assets.HEALTH_DISPLAY+ player.currentHealth;
//				_ce.stage.addChild(text);
//				text.x = 50;
//				text.y = 50;
//				text2= new TextField();
//				text2.textColor = 0xFFFFFF;
//				text2.text=Assets.COUNT_DISPLAY + enemyThrowList.length;
//				_ce.stage.addChild(text2);
//				text2.x = 50;
//				text2.y = 100;
			}
		}
		
		protected function throwAttack(event:TimerEvent):void
		{
			if(!projectileList)
				projectileList = new Vector.<Bullet>();
			
			
			if(enemyThrowList){
				for(var k:int = 0; k < enemyThrowList.length; k++){
					if(k%(enemyThrowList.length/5)==0){
						var enemy:Skullbaby = enemyThrowList[k];
						var enemyPoint:Point = new Point(enemy.x,enemy.y);
						var dummyPoint:Point = new Point(player.x,player.y);
						var angleTo:Number = direction(enemyPoint, dummyPoint);
						var bullet:Bullet = new Bullet(Assets.ENEMY_BULLET, {x:enemy.x, y:enemy.y, speed:7, angle:angleTo, maxHealth:1});
						add(bullet);
						projectileList.push(bullet);
					}
				}
			}
		}
		
		private function generateThrowingEnemy():void{
			
//			timer = new Timer(500);
//			timer.start();
//			timer.addEventListener(TimerEvent.TIMER, throwAttack );
			
			if(!enemyThrowList)
				enemyThrowList = new Vector.<Skullbaby>();
			if(!shadowThrowList)
				shadowThrowList = new Vector.<Skullbaby>();
			
			var count:int = 6;
			
			while(count--){
				var enemy:Skullbaby = new Skullbaby(Assets.ENEMY_SKULLBABY, {x: 100, y: 150, width: 1, height: 1, maxHealth: 100, ghost:false, id:count});
				var shadow:Skullbaby = new Skullbaby(Assets.ENEMY_SKULLBABY, {x: 100, y: 150, width: 1, height: 1, maxHealth: 100, ghost:true, id:count});
				enemy.registration = "center";
				shadow.registration = "center";
				
				var distance:Number = Math.random()*5+700;
//				var distance:Number = 450;
				var angle:Number = Math.random()*2*Math.PI;
				
				enemy.x = player.x + distance*Math.cos(angle);
				enemy.y = player.y + distance*Math.sin(angle);
	
				enemy.group = 3;
				
				add(enemy);
				enemyThrowList.push(enemy);
				
				shadow.x = player.x + distance*Math.cos(angle);
				shadow.y = player.y + distance*Math.sin(angle);
				
				shadow.group = 3;
				
				add(shadow);
				shadowThrowList.push(shadow);
				
			}
		}
		
		private function generateParticles():void{
			speedList = new Vector.<Point>(); 
			particleList= new Vector.<CitrusSprite>();
			var count:int = 7;
			
			while(count-->0){
				
				var particle:CitrusSprite = new CitrusSprite("particle", {x: 100, y: 150, width: 1, height: 1});
				particle.registration = "center";
				add(particle);
				
				var spawn:Point = _camera.pointFromLocal(Math.random()*atmosphereRange, Math.random()*atmosphereRange);
				particle.x = spawn.x;
				particle.y = spawn.y;
				
				var circle:Shape = new Shape();
				var shade:int = Math.random()* 256;
				
				var colorTransform:ColorTransform = new ColorTransform(1,1,1,Math.random()*.3+.1,255,0,255,0);
				circle.graphics.beginFill(0x000000);
				var radius:int = Math.random()*200 ;//+ 10 + ((Math.random()>.9)? 50*Math.random():0) + ((Math.random()>.95)? 100*Math.random():0);
				particle.parallaxX = 200/radius;
				particle.parallaxY = 200/radius;
				circle.graphics.drawCircle(radius,radius,radius);
				
				var bmpData:BitmapData = new BitmapData(radius*2, radius*2, true, 0x000000);
				bmpData.draw(circle,null,colorTransform);
				
				var texture:Texture = Texture.fromBitmapData(bmpData);
				var image:Image = new Image(texture);
				particle.view = image;
				
				particle.group = 4;
				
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
					
			if(!controlsEnabled)
				return;
			
			player.state = player.WALK;
			player.healing = .95;
			mouseDown = true;
			offset = new Vector3D(_ce.mouseX, _ce.mouseY, getTimer(),0);
		}
		
		private function touchEnd(e:MouseEvent):void{
			
			if(!controlsEnabled)
				return;
			
			line.graphics.clear();
			player.healing = 1;
			projection.visible = false;
			
			var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
			var _dummy:Point = new Point(player.x, player.y);
			var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
			var timeDelay:Number = (getTimer()-offset.z)/1000;
			
			if(timeDelay>DASH_STRONG_TIME){
				player.state = player.SLASH;
			}else if(timeDelay<DASH_STRONG_TIME && timeDelay>DASH_WEAK_TIME){
				player.state = player.IDLE;
			}else if(timeDelay>0 && timeDelay<DASH_WEAK_TIME){
				player.state = player.DASH;
			}
			
			var angle:Number = direction(_dummy,new Point(player.x + dx,player.y + dy));
			switch(player.state){
				case player.DASH:
					if(!disableRecoil){
						player.currentHealth-=10;
					}
//					Tweener.addTween(player, 
//						{
//							x:player.x + dx*1.35,
//							y:player.y + dy*1.35,
//							time: timeDelay,
//							transition:"easeOut",
//							overwrite:true
//							,onComplete: function completed():void{player.state=player.IDLE;}
//						});	
					Tweener.addTween(xyGhost, 
						{
							x:xyGhost.x + dx*1.35,
							y:xyGhost.y + dy*1.35,
							time: timeDelay,
							transition:"easeOut",
							overwrite:true
						});	
					totem.x = player.x;
					totem.y = player.y;
					Tweener.addTween(totem, 
						{
							x:totem.x + dx*1.35,
							y:totem.y + dy*1.35,
							time: timeDelay,
							transition:"easeOut",
							overwrite:true
							,onComplete: function func():void{player.state=player.IDLE}
						});	
					break;
				case player.SLASH:
//					Tweener.addTween(player, 
//						{
//							x:player.x+dx*.05,// + dx*1.35,
//							y:player.y+dx*.05,// + dy*1.35,
//							time: .17,
//							transition:"easeOut",
//							overwrite:true
//							,onComplete: function completed():void{player.state=player.STRIKING; }
//						});	
					Tweener.addTween(xyGhost, 
						{
							x:xyGhost.x+dx*.05,// + dx*1.35,
							y:xyGhost.y+dx*.05,// + dy*1.35,
							time: .17,
							transition:"easeOut",
							overwrite:true
						});	
					totem.x = player.x;
					totem.y = player.y;
					Tweener.addTween(totem, 
						{
							x:totem.x + dx*.05,
							y:totem.y + dy*.05,
							time: .17,
							transition:"easeOut",
							overwrite:true
							//,onComplete: function func():void{player.state=player.IDLE}
						});	
					break;
				default:
					break;
			}	
			mouseDown = false;
			offset = null;
			dx = dy = 0;
		}
		
		override public function update(timeDelta:Number):void{

			zenBar.graphics.clear();
			updateHUD(player);
			for each(var enemy:Skullbaby in enemyThrowList){
				updateHUD(enemy);
			}
			
			if(gameOver()){
				return;
			}
			
			super.update(timeDelta);
//			for each(var obj:CitrusObject in this.objects){
//				obj.update(timeDelta);
//			}
//			var swap:Number = 0;
//			for(var index:Number = 1; index < this.objects.length; index++){
//								trace(objects[index]);
//								if(objects[index] is Ground){
//									swap++;
//								}else{
//									this.swapChildrenAt(index,swap);
//								}
//							}
			player.update(timeDelta);
			player.updateState();
			player.updateAlpha();
			animateProjectiles(timeDelta);
			animateEnemies(timeDelta);
			animateAtmosphere();
		}
		
		private function enterFrame(e:*):void{

			if(gameOver()){
				return;
			}
	

			if(!controlsEnabled)
				return;
			
			if(mouseDown){
				runPlayerLogic();
			}
			cheatingFrames();
		}
		
		private function runPlayerLogic():void
		{
			var _camera_pointFromLocal_ce_mouse:Point = _camera.pointFromLocal(_ce.mouseX, _ce.mouseY);
			var _camera_pointFromLocal_offset:Point = _camera.pointFromLocal(offset.x, offset.y);
			var _dummy:Point  = new Point(player.x, player.y);
			var _camera_pointToLocal_dummy:Point = _camera.pointToLocal(_dummy);
			
			//get how far mouse has moved 	
			dx = (_ce.mouseX-offset.x);
			dy = (_ce.mouseY-offset.y);
			
			//get direction of movement
			//get the timedelay
			//get the magnitude of displacement
			//cap displacement at "dragRange"
			var angle:Number = direction(_dummy,new Point(dx+player.x,dy+player.y));
			var timeDelay:Number = (getTimer()-offset.z)/1000;
			displacement = getDistance(new Point(0,0),new Point(dx,dy));
			displacement = Math.min(displacement, dragRange);
			
			//below is a function that adjusts the growth rate of the
			//player speed
			
			//the function grows slowly then quickly to give
			//fine-tuned motion at the beginning of player movement
			
			//use displacement as x where 0 <= displacement <= dragRange
			//f(x) = ( 2^x- 1)/7  with domain 0 <= x <= 3 and range 0 <= y <=1
			var modfunc:Number = (Math.pow(2, displacement/dragRange*3)-1)/7 ;
			
			//the function now takes into account player speed bounds by doing
			//player's current speed = f(x)*max + min
			var movementRange:Number = modfunc * player.maxSpeed + player.minSpeed;
			
			//update the player speed (if necessary, so far is not)
			player.currentSpeed = movementRange;
			
			//set state and animation based on speed
			if(movementRange>player.sprintspeed){
				player.state = player.SPRINT;
			}else if(movementRange>player.runspeed){
				player.state = player.RUN;
			}else if(movementRange>player.walkspeed || displacement > 50){
				player.state = player.WALK;
			}else{
				
				//this subroutine determines if the player
				//is pivoting about a stationary point
				
				//if so it sets the state to player.PIVOT
				
				//get the summation of the last 15 angles
				var keyAngle:Number =0;
				for each(var num:Number in lastAngles){
					keyAngle += num;
				}
				
				//average them
				keyAngle /= lastAngles.length;
				
				//take difference of current angle
				keyAngle -= angle;

				//remove oldest angle
				if(lastAngles.length > 15){
					lastAngles.splice(0,1);
				}
				
				//add current angle
				lastAngles.push(angle);
				
				//check to see if there was insignificant 
				//change in angle
				if(Math.abs(keyAngle*180/Math.PI) < .5){
					player.state = player.IDLE;
				}else{
					//otherwise change was significant
					player.state = player.PIVOT;
				}
			}
			
			//move if the player is trying to move
			if(displacement < 50){
				displacement = 50;
			}else if(
				previousDisplacement-previousDisplacement+30
				> displacement || displacement > 
				previousDisplacement+previousDisplacement-20){
			}else if(displacement <= dragRange) {
				player.body.SetLinearVelocity(
					new b2Vec2(
						Math.cos(angle)*movementRange*speedConverter
						,Math.sin(angle)*movementRange*speedConverter
					)
				);
				
				xyGhost.x+= Math.cos(angle)*movementRange;
				xyGhost.y+= Math.sin(angle)*movementRange;
			}
			
			if(!previousDisplacement){
				previousDisplacement = displacement;
			}else if(getTimer()%3==0){
				previousDisplacement = displacement;
			}
			
			projection.rotation = angle*180/Math.PI;
			projection.x = player.x + dx;
			projection.y = player.y + dy;
			
			line.graphics.clear();
			line.graphics.lineStyle(1, 0xFF00FF, 1,true,null,"round",null,15);
			line.graphics.moveTo(offset.x, offset.y ); 
			line.graphics.lineTo(offset.x+ displacement*Math.cos(angle) , offset.y + displacement*Math.sin(angle)); 
			line.graphics.lineStyle(1, 0xFF00FF, 1,true,null,"round",null,15);
			line.graphics.drawCircle(offset.x,offset.y,displacement+30);
			line.graphics.lineStyle(1, 0xFF00FF, 1,true,null,"round",null,15);
			line.graphics.drawCircle(offset.x,offset.y,displacement-20);
			
			xyGhost.rotation = player.rotation= angle*180/Math.PI;	
			
			if(timeDelay>DASH_STRONG_TIME){
				projection.visible = false;
			}else if(timeDelay>DASH_WEAK_TIME){
				projection.visible = true;
			}else if(timeDelay>0){
				projection.visible = true;
			}
		}
		
		private function cheatingFrames():void{
			if(!cheat) 
				return;
//			text.text=Assets.HEALTH_DISPLAY + player.currentHealth;
//			text2.text=Assets.COUNT_DISPLAY + enemyThrowList.length;
		}
		
		private function updateHUD(actor:Actor):void
		{
			var temp:Point =  camera.pointToLocal(new Point(actor.x,actor.y - 50));
			var barSize:Number = 50;
			var ratio:Number = barSize/actor.maxHealth;
			var health:Number = Math.max(actor.currentHealth,0);
			
			zenBar.graphics.lineStyle(3, 0xFFFFFF, 1,true,null,"square",null,15);
			zenBar.graphics.moveTo(temp.x + barSize/2,temp.y);
			zenBar.graphics.lineTo(temp.x - barSize/2,temp.y);
			
			zenBar.graphics.lineStyle(3, 0xFF00FF, 1,true,null,"square",null,15);
			zenBar.graphics.moveTo(temp.x + (health*ratio)/2,temp.y);
			zenBar.graphics.lineTo(temp.x - (health*ratio)/2,temp.y);
		}
		
		private function animateProjectiles(timeDelta:Number):void
		{
			for each (var bullet:Bullet in projectileList){
					bullet.update(timeDelta);
			}
		}
		
		private function animateEnemies(timeDelta:Number):void
		{
			if(enemyThrowList && shadowThrowList){
				for(var k:int = 0; k < enemyThrowList.length; k++){
				
					var speed:Number = 10;
					var angularSpeed:Number = 2/180*Math.PI;
					var sign:Number = 1;
				
					var enemy:Skullbaby = shadowThrowList[k];
					enemy.visible=false;
					var shadow:Skullbaby = enemyThrowList[k];
					
					var enemyPosition:b2Vec2 = enemy.body.GetWorldCenter();
					var shadowPosition:b2Vec2 = shadow.body.GetWorldCenter();
					var playerPosition:b2Vec2 = player.body.GetWorldCenter();
					
					var enemyPoint:Point = new Point(enemy.x,enemy.y);
					var shadowPoint:Point =  new Point(shadow.x, shadow.y);
					var dummyPoint:Point = new Point(player.x,player.y);
					
					var angleTo:Number = direction(enemyPoint, dummyPoint);
					var shadowAngleTo:Number = direction(
						new Point(shadowPosition.x,shadowPosition.y),
						new Point(playerPosition.x,playerPosition.y)
					);
					
					var angleFrom:Number = direction(dummyPoint, enemyPoint);
					var shadowAngleFrom:Number = direction(
						new Point(playerPosition.x,playerPosition.y),
						new Point(shadowPosition.x,shadowPosition.y)	
					);
					
					var distance:Number = getDistance(dummyPoint,enemyPoint);
					var shadowDistance:Number = getDistance(
						new Point(playerPosition.x,playerPosition.y), 
						new Point(shadowPosition.x,shadowPosition.y)	
					);
//					player.x=0;
//					player.y=0; 
//					var x:Number = player.body.GetWorldCenter().x;
//					var y:Number = player.body.GetWorldCenter().y;
//					player.x=5;
//					player.y=5;
//					x= player.body.GetWorldCenter().x-x;
//					y= player.body.GetWorldCenter().y-y;
//					
//					player.body.SetPosition(new b2Vec2(0,0));
//					x=player.x;
//					y=player.y;
//					player.body.SetPosition(new b2Vec2(1,1));
//					x=player.x-x;
//					y=player.y-y;
//					
//					trace(playerPosition.x," , ",playerPosition.y);
//					trace(player.x," , ", player.y);
//					trace(x," , ", y);
//					trace(shadowDistance);
					
					var inner:Number = 100;
					var outer:Number = 500;
					
					if(zenBar){
						var color:Number;
						switch(enemyThrowList.length-k-1){
							case 0:
								color= 0xff0000;
								break;
							case 1:
								color= 0x00ff00;
								break;
							case 2:
								color= 0x0000ff;
								break;
							case 3:
								color= 0xff88ff;
								break;
							case 4:
								color= 0xffff88;
								break;
							case 5:
								color= 0Xff8800;
								break;
						}
						zenBar.graphics.lineStyle(2,color);
						var enemyp:Point = camera.pointToLocal(enemyPoint);
						var shadowp:Point = camera.pointToLocal(shadowPoint);
						zenBar.graphics.moveTo(enemyp.x,enemyp.y);
						zenBar.graphics.lineTo(shadowp.x,shadowp.y);
					}
					
					//values for physics motion
					var ghostSpeed:Number = 50;
					var tangentialVelocity:b2Vec2 = player.body.GetWorldCenter().Copy();
//					var tangentialVelocity:b2Vec2 = new b2Vec2(player.x,player.y);
					tangentialVelocity.Subtract(shadow.body.GetWorldCenter());
//					tangentialVelocity.Subtract(new b2Vec2(shadow.x,shadow.y));
					tangentialVelocity.Normalize();
//					tangentialVelocity.Multiply(13 + 1*.5);
					tangentialVelocity.Multiply(distance/(outer));
					//tangentialVelocity.Multiply(1/distance);
					var gravitationalVelocity:b2Vec2 = tangentialVelocity.Copy();
					tangentialVelocity.Set(tangentialVelocity.y,-tangentialVelocity.x);

					if(k%2==0 && false){
						tangentialVelocity.NegativeSelf();
						sign*=-1;
					}
					
					
					enemy.update(timeDelta);
					shadow.update(timeDelta);
					
					
					//standard logic
					if(enemy.scheduledForDeath){
						//remove the enemy from the list
						enemyThrowList.splice(k,1);
					}else if((inner <= distance && distance <=outer + 100)){
						
						//enemy is within firing range, will circulate target
						angleFrom+= angularSpeed*sign;
						enemy.x = player.x + distance*Math.cos(angleFrom);
						enemy.y = player.y + distance*Math.sin(angleFrom);
						
					}else if(distance > outer ){
						
						//enemy must close distance before firing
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
						
					}else if(distance<inner){
						
						//hero too close to enemy, enemy must dodge
						enemy.x -= 2*speed*Math.cos(angleTo);
						enemy.y -= 2*speed*Math.sin(angleTo);
			
					}
		
					//enemy will always try to face hero
					//skullbabies are silly though, will sometimes do flips for fun
					enemy.rotation = 180/Math.PI*Math.tan(angleTo);

					//shadow logic
					if(shadow.scheduledForDeath){
						//remove the enemy from the list
						shadowThrowList.splice(k,1);
					}else if(inner/30 <= shadowDistance && shadowDistance <=(outer+100)/30){
						
						trace("in range");
						shadowAngleFrom+=angularSpeed*sign;
						var newPos:b2Vec2 = new b2Vec2(
							player.x + shadowDistance*Math.cos(shadowAngleFrom)-enemy.x,
							player.y + shadowDistance*Math.sin(shadowAngleFrom)-enemy.y
						);
						
//						enemy.x = player.x + distance*Math.cos(angleFrom);
//						enemy.y = player.y + distance*Math.sin(angleFrom);
//						
//						var vec:b2Vec2 = new b2Vec2(
//							shadowDistance*Math.cos(shadowAngleFrom),
//							shadowDistance*Math.sin(shadowAngleFrom)
//						);
//						
						var vec:b2Vec2 = new b2Vec2(
							playerPosition.x + shadowDistance*Math.cos(shadowAngleFrom),
							playerPosition.y + shadowDistance*Math.sin(shadowAngleFrom)
						);
						
						var speedt:Number = newPos.Length();
//						trace(speedt*.05);
//						vec.Multiply(.01);
//						shadow.body.SetLinearVelocity(vec);
//						shadow.body.SetLinearVelocity(movement);
						vec.Subtract(shadowPosition);
						vec.Multiply(20);
//						vec.Multiply(1/6000);
//						trace(vec.x,", ",vec.y);
//						vec.Multiply(1/30);
						shadow.body.SetLinearVelocity(vec);
//						tangentialVelocity.Add(gravitationalVelocity);
//						shadow.body.SetLinearVelocity(tangentialVelocity);
//						shadow.body.ApplyForce( gravitationalVelocity, shadowPosition);
						
					}else if(shadowDistance > outer/30){
						
						trace("too far @@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@@");
						//move closer to player
						var shadowBefore:Point = new Point(
							playerPosition.x*30 + shadowDistance*30*Math.cos(shadowAngleFrom),
							playerPosition.y*30 + shadowDistance*30*Math.sin(shadowAngleFrom));
						angularSpeed = speed/(shadowDistance*30-outer+speed);
						shadowAngleFrom-= angularSpeed*sign;
						var shadowAfter:Point = new Point(
							playerPosition.x*30 + shadowDistance*30*Math.cos(shadowAngleFrom),
							playerPosition.y*30 + shadowDistance*30*Math.sin(shadowAngleFrom));
						
//						var before:Point = new Point(
//							player.x + shadowDistance*Math.cos(shadowAngleFrom),
//							player.y + shadowDistance*Math.sin(shadowAngleFrom));
//						angularSpeed = speed/(shadowDistance-outer/30+speed/30);
//						shadowAngleFrom+= angularSpeed*sign;
//						var after:Point = new Point(
//							player.x + shadowDistance*Math.cos(shadowAngleFrom),
//							player.y + shadowDistance*Math.sin(shadowAngleFrom));
						
						trace(speed*Math.cos(shadowAngleTo) + (shadowBefore.x - shadowAfter.x));
						trace(speed*Math.sin(shadowAngleTo) + (shadowBefore.y - shadowAfter.y));
						//					shadow.x = 0;
						//					shadow.y = 0;
//						shadow.x+= (speed*Math.cos(shadowAngleTo) + (shadowBefore.x - shadowAfter.x));
//						shadow.y+= (speed*Math.sin(shadowAngleTo) + (shadowBefore.y - shadowAfter.y));
						var vec:b2Vec2 = new b2Vec2(
							speed*Math.cos(shadowAngleTo) + (shadowBefore.x - shadowAfter.x),
							speed*Math.sin(shadowAngleTo) + (shadowBefore.y - shadowAfter.y)
						);
						//vec.NegativeSelf();
//						vec.Set(vec.y,vec.x);
//						vec.NegativeSelf();
						
						trace(vec.x,",",vec.y);
//						vec.Multiply(1/30);
//						vec.Multiply(20);
//						vec.Multiply(1/30);
//						vec.Add(shadowPosition);
//						shadow.body.SetPosition(vec);
						//convert to meters then multiply by 20
						vec.Multiply((16 + 1*.5)/30);
						shadow.body.SetLinearVelocity(vec);
//						gravitationalVelocity.Multiply(10);
//						shadow.body.ApplyForce( gravitationalVelocity, shadow.body.GetWorldCenter());
						
					}else if(shadowDistance < inner/30){
						
						trace("too close");
				
						//hero too close to enemy, enemy must dodge
//						shadow.x -= 2*speed*Math.cos(shadowAngleTo);
//						shadow.y -= 2*speed*Math.sin(shadowAngleTo);
						//shadow.body.SetLinearVelocity(tangentialVelocity);
//						gravitationalVelocity.Multiply(-5);
						var vec:b2Vec2 = new b2Vec2(
							-2*speed*Math.cos(shadowAngleTo),
							-2*speed*Math.sin(shadowAngleTo)
						);
						trace(vec.x,",",vec.y);
						vec.Multiply((16 + 1*.5)/30);
						shadow.body.SetLinearVelocity(vec);
						
					}
					
					//enemy will always try to face hero
					//skullbabies are silly though, will sometimes do flips for fun
					shadow.rotation = 180/Math.PI*Math.tan(angleTo);
					
				}

			}
		}
		
		private function animateAtmosphere():void
		{
			if(particleList){
				for(var j:int = 0; j< particleList.length;j++){
					var particle:CitrusSprite = particleList[j] as CitrusSprite;
					if(getDistance(camera.pointFromLocal(player.x,player.y), camera.pointFromLocal(particle.x,particle.y))>atmosphereRange){
						particle.view.alpha = 0;
						Tweener.addTween(particle.view, {alpha:Math.random()*.3+.1, time:10});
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
			
			if(enemyThrowList.length==0){
				player.currentHealth = -1;
				text2= new TextField();
				text2.textColor = 0xFFFFFF;
				_ce.stage.addChild(text2);
				text2.x = 50;
				text2.y = 50;
				text2.text=" YOU \nWON!";
				text2.scaleX = 50;
				text2.scaleY = 20;
				return true;
			}else if(player.currentHealth<0 && !invincible){
				player.currentHealth = -1;
				text= new TextField();
				text.textColor = 0xFFFFFF;
				_ce.stage.addChild(text);
				text.x = 50;
				text.y = 50;
				text.text="GAME \nOVER!";
				text.scaleX = 50;
				text.scaleY = 20;
				return true;
			}	
			
			return false;
		}
	
		private function direction (v1:Point, v2:Point):Number
		{
			var dX:Number = v2.x - v1.x;
			var dY:Number = v2.y - v1.y;
			return Math.atan2(dY,dX);
		}
		
		private function getDistance (v1:Point, v2:Point):Number
		{
			var dX:Number = v2.x - v1.x;
			var dY:Number = v2.y - v1.y;
			return Math.sqrt(dX*dX+dY*dY);
		}

		public function get controlsEnabled():Boolean
		{
			return _controlsEnabled;
		}

		public function set controlsEnabled(value:Boolean):void
		{
			_controlsEnabled = value;
		}

		public function get totem():Point
		{
			return _totem;
		}

		public function set totem(value:Point):void
		{
			_totem = value;
		}


	}
}