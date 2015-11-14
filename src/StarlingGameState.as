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
	import Box2D.Dynamics.b2DebugDraw;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.starling.StarlingCitrusEngine;
	import citrus.core.starling.StarlingState;
	import citrus.datastructures.PoolObject;
	import citrus.objects.Box2DObjectPool;
	import citrus.objects.CitrusSprite;
	import citrus.objects.CitrusSpritePool;
	import citrus.objects.rube.IRubeObject;
	import citrus.physics.box2d.Box2D;
	import citrus.utils.objectmakers.ObjectMakerStarling2;
	import citrus.view.ACitrusCamera;
	import citrus.view.starlingview.StarlingArt;
	import citrus.view.starlingview.StarlingCamera;
	import citrus.view.starlingview.StarlingView;
	
	import starling.display.Image;
	import starling.events.Event;
	import starling.filters.ColorMatrixFilter;
	import starling.textures.Texture;
	import starling.utils.AssetManager;
	import citrus.core.CitrusObject;

	public class StarlingGameState extends StarlingState
	{
		private var mouseDown:Boolean = false;
		private var offset:Vector3D = new Vector3D();
		
		//entity pools
		private var skullbabyPool:Box2DObjectPool;
		private var bulletPool:Box2DObjectPool;
		private var particlePool:CitrusSpritePool;
		
		//entity lists
		private var particleList:Vector.<Particle>;
		private var skullbabyList:Vector.<Skullbaby>;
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
		private var screenWidth:Number;
		private var screenHeight:Number;
		private var particleCount:Array;
		private var starlingart:Object;
		private var colorFilter:ColorMatrixFilter;
		
		public function StarlingGameState() {
			super();
		}
		
		override public function initialize():void {
		
			super.initialize();
			
			particleList= new Vector.<Particle>();
			totem = new Point();
			
			// load assets, then draw screen
			loadAssets();
			
			 //create the physics
			_box2D = new Box2D("Box2D");
			add(_box2D);
			_box2D.world.SetGravity(new b2Vec2(0,0));
			_box2D.world.SetContactListener(new GameContactListener());
			_box2D.visible = false;
			(_box2D.debugView.debugDrawer as b2DebugDraw).SetFillAlpha(0);
			
			//generate RUBE level
//			var JSONData:String = Assets.getJSON("testlevel");
//			var JSONData:String = Assets.getJSON("level1");
//			
//			var vCustomClass:Vector.<Class> = new Vector.<Class>();
//			vCustomClass.push( Ground );
//			
//			var vRubeObjects:Vector.<IRubeObject> = ObjectMakerStarling2.FromRUBE( 
//				JSONData,
//				vCustomClass,
//				_ce as StarlingCitrusEngine);
			
			
			//player uses STAGE COORDINATES
			player= new Player(Assets.HERO, {
				x:0,
				y:0,
				maxSpeed:10,
				minSpeed:1,
				healing:1,
				currentSpeed:100,
				maxHealth:200,
				healthRegen:3/5,
				healingTimer:3500,
				healingMultiplier:7
			});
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
			
			initializePools();
			
			
			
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
			var zoom:Number = 1;
			screenWidth = Capabilities.screenResolutionX*zoom;
			screenHeight = Capabilities.screenResolutionY*zoom;
			atmosphereRange = Math.sqrt(screenWidth*screenWidth+screenHeight*screenHeight);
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
			_camera.zoomFit(screenWidth,screenHeight, true);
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
			//generateParticles();
			generateThrowingEnemy();
			
			//cheat on or cheat off
			addCheatSettings();
		
		}
		
		private function initializePools():void
		{
			
			//create pools
			var poolList:Vector.<PoolObject> =  new Vector.<PoolObject>();
			
			poolList.push(
				skullbabyPool = new Box2DObjectPool(Skullbaby, {
					maxHealth: 100
					,healthRegen:0
					,ghost:false
					}
				)
			);
			
			poolList.push(
				bulletPool = new Box2DObjectPool(Bullet, {
					maxHealth: 1
					,healthRegen:0
					,recoil:1000
					}
				)
			);
			
			poolList.push(
				particlePool = new CitrusSpritePool(Particle,{})
			);
			
			for each(var poolObject:PoolObject in poolList){
				addPoolObject(poolObject);
			}
			
			skullbabyPool.initializePool(6);
			bulletPool.initializePool(25);
			particlePool.initializePool(120);
			
			
			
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

		}
		
		protected function throwAttack(event:TimerEvent):void
		{
			if(!projectileList)
				projectileList = new Vector.<Bullet>();
			
			
			if(skullbabyList){
				for(var k:int = 0; k < skullbabyList.length; k++){
					if(k%(skullbabyList.length/5)==0){
						var enemy:Skullbaby = skullbabyList[k];
						if(enemy.state==Skullbaby.SLEEP)
							continue;
						var enemyPoint:Point = new Point(enemy.x,enemy.y);
						var dummyPoint:Point = new Point(player.x,player.y);
						var angleTo:Number = direction(enemyPoint, dummyPoint);
						
						var bullet:Bullet = bulletPool.get({
							x:enemy.x
							,y:enemy.y
							,speed:7
							,angle:angleTo
							,currentHealth:1

						}).data as Bullet;

						bullet.reset();
				
						projectileList.push(bullet);
					}
				}
			}
		}
		
		private function generateThrowingEnemy():void{
			
			timer = new Timer(500);
			timer.start();
			timer.addEventListener(TimerEvent.TIMER, throwAttack );
			
			if(!skullbabyList)
				skullbabyList = new Vector.<Skullbaby>();
			
			var count:int = 6;
			
			while(count--){
				
				var distance:Number = Math.random()*5+700;
				var angle:Number = Math.random()*2*Math.PI;
				
				var enemy:Skullbaby = skullbabyPool.get({
					x:  player.x + distance*Math.cos(angle), 
					y: player.y + distance*Math.sin(angle)
				}).data as Skullbaby;
				
				enemy.registration = "center";
				enemy.group = 3;

				skullbabyList.push(enemy);
			}
		}
		
		private function generateParticles():void{
			speedList = new Vector.<Point>(); 
//			particleList= new Vector.<CitrusSprite>();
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
				circle.graphics.drawRoundRect(radius/2,radius/2,radius,radius,radius*.25,radius*.25);
				circle.graphics.beginFill(0x000000);
				var offset:Number = .7;
				circle.graphics.drawRoundRect(
					radius/2+radius*(1-offset)/2,
					radius/2+radius*(1-offset)/2,
					radius*offset,radius*offset,
					radius*.25*offset,radius*.25*offset);
				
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
						player.currentHealth-=1;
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

			trace(starlingart);
//			if(starlingart){
				if(!colorFilter){
					colorFilter = new ColorMatrixFilter();
				}else{
					colorFilter.reset();
					colorFilter.invert();
				}
//				(this as Sprite).filter = colorFilter;
//			}else{
//				starlingart = (_ce.state.view.getArt(camera));
//			}
			
			var objectBounds:Rectangle = new Rectangle();
			bulletPool.foreachRecycled(function(bullet:Bullet):Boolean
			{
				if(!camera.contains(bullet.x,bullet.y)){
					bullet.kill = true;
				}
				
				//returning false tells
				//the parent object to 
				//continue looping
				return false;
			});
			
			
			//var for tracking how many 
			//particles are on each region
			//of the map. Set up here if
			//not already set up
//			if(!particleCount){
				
//			}
			trace(particlePool.length);
			
			resetParticleCount();
			Particle.updateAngle();
			particlePool.foreachRecycled(function(particle:Particle):Boolean{
				
				//the first thing to do is
				//to update this particle
				particle.update(timeDelta);
				
				//we will kill this particle
				//unless we find it within 
				//the region defined by
				//a rectangle three times 
				//the size of the viewport.
				//therefore the region may be 
				//subdivided into 9ths
				particle.kill = true;
				for(var i:int = 0; i < 3; i++){
					
					//the outer loop looks
					//for the particle from 
					//left to right
					var shiftX:Number = screenWidth*(i-1);
					for(var j:int = 0; j < 3; j++){
						
						//the inner loop looks
						//for the particle from 
						//top to bottom
						var shiftY:Number = screenHeight*(j-1);
					
						//check if this 9th of
						//the render region contains
						//the particle
						if(camera.contains(
							particle.x + shiftX
							, particle.y + shiftY) 
						){
							//don't kill the particle
							//iff the particle is 
							//in the region 
							particle.kill = false;
							particleCount[i][j]++;	
							
							if( particleCount[i][j]<particlesPerRegionLimit ){
								//if keeping this particle
								//violates the region limit
								//then kill it instead
								particle.kill = true;
								particleCount[i][j]--;	
								
							}
							
							
						}
					}
				}
			
				
				//returning false tells
				//the parent object to 
				//continue looping 
				//on this method
				return false;
			});
			
			var counter:String = "\n";
			var particlesPerRegionLimit:Number = 6;
			//we need to generate the right
			//number of particles per region
			//check if count is too low for each
			//region and generate particles
			//if this is the case
			for(var i:int = 0; i <3; i++){
				var shiftX:Number = screenWidth*(i-1);
				for(var j:int = 0; j <3; j++){
					var shiftY:Number = screenHeight*(j-1);
					trace(
						Math.floor(shiftX+(view as StarlingView).viewRoot.x),
						Math.floor(shiftY+(view as StarlingView).viewRoot.y)
					);
					if(particleCount[i][j]<particlesPerRegionLimit){
						/*generate more particles iff count permits
						and this is not the current region
						
						loop invariant: the current region will 
						always have count>limit since current region
						was an exterior region at least one tick
						before becoming the current region
						therefore, all necessary generation will
						have been performed in the previous tick
						
						this invariant is true except when the 
						level initially loads*/
						
						var point:Point = camera.pointToLocal( new Point(
							(view as StarlingView).viewRoot.x
							,(view as StarlingView).viewRoot.y)
						);

						(particlePool.get({
							 x: Math.floor(
								   Math.random()*screenWidth
								 - point.x
								 - shiftX)
							,y: Math.floor(
								  Math.random()*screenHeight
								- point.y 
								- shiftY)
						}).data as Particle).reset();

						particleCount[i][j]++;
					}
				}
			}
			var sum:Number = 0;
			for(i = 0; i < 3; i++){
				counter+=("\n");
				for(j = 0; j < 3; j++){
					counter+=(", "+ particleCount[i][j]);
					sum+=particleCount[i][j];
				}
			}
			
			trace(counter,sum,particlePool.length);
			
			zenBar.graphics.clear();
			updateHUD(player);
			for each(var enemy:Skullbaby in skullbabyList){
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
//			trace(skullbabyList.length);
		}
		
		private function resetParticleCount():void
		{
			particleCount = [
				[0,0,0]
				,[0,0,0]
				,[0,0,0]
			];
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
			if(skullbabyList){
				for(var k:int = 0; k < skullbabyList.length; k++){
				
					var speed:Number = 10;
					var angularSpeed:Number = 2/180*Math.PI;
					var sign:Number = 1;
				
					var skullbaby:Skullbaby = skullbabyList[k];
					
					
					var skullbabyPosition:b2Vec2 = skullbaby.body.GetWorldCenter();
					var playerPosition:b2Vec2 = player.body.GetWorldCenter();
					
//					trace(k,skullbabyPosition.x*30,skullbabyPosition.y*30);
					
					var angleTo:Number = direction(
						new Point(skullbabyPosition.x,skullbabyPosition.y),
						new Point(playerPosition.x,playerPosition.y)
					);
		
					var angleFrom:Number = direction(
						new Point(playerPosition.x,playerPosition.y),
						new Point(skullbabyPosition.x,skullbabyPosition.y)	
					);
					
					var distanceInMeters:Number = getDistance(
						new Point(playerPosition.x,playerPosition.y), 
						new Point(skullbabyPosition.x,skullbabyPosition.y)	
					);
					
					var dashRange:Number = 100;
					var inner:Number = 100;
					var outer:Number = 500;
				
					if(k%2==0 && true){
						sign*=-1;
					}
					
					skullbaby.update(timeDelta);

					if(skullbaby.state == Skullbaby.SLEEP){
						
						continue;
					}
					
					//shadow logic
					if(skullbaby.scheduledForDeath){
						//remove the enemy from the list
						skullbabyList.splice(k,1);
						
					}else if(inner/30 <= distanceInMeters && distanceInMeters <=(outer+100)/30){
						
						angleFrom+=angularSpeed*sign;
						
						var velocity1:b2Vec2 = new b2Vec2(
							playerPosition.x + distanceInMeters*Math.cos(angleFrom),
							playerPosition.y + distanceInMeters*Math.sin(angleFrom)
						);
						
						velocity1.Subtract(skullbabyPosition);
						velocity1.Multiply(20);
						skullbaby.body.SetLinearVelocity(velocity1);
						
					}else if(distanceInMeters > outer/30){
						
						//move closer to player
						var shadowBefore:Point = new Point(
							playerPosition.x*30 + distanceInMeters*30*Math.cos(angleFrom),
							playerPosition.y*30 + distanceInMeters*30*Math.sin(angleFrom));
						angularSpeed = speed/(distanceInMeters*30-outer+speed);
						angleFrom-= angularSpeed*sign;
						var shadowAfter:Point = new Point(
							playerPosition.x*30 + distanceInMeters*30*Math.cos(angleFrom),
							playerPosition.y*30 + distanceInMeters*30*Math.sin(angleFrom));
				
						var velocity2:b2Vec2 = new b2Vec2(
							speed*Math.cos(angleTo) + (shadowBefore.x - shadowAfter.x),
							speed*Math.sin(angleTo) + (shadowBefore.y - shadowAfter.y)
						);
						
						velocity2.Multiply((16 + 1*.5)/30);
						skullbaby.body.SetLinearVelocity(velocity2);
					}else if(distanceInMeters < inner/30){
						
						var velocity3:b2Vec2 = new b2Vec2(
							-2*speed*Math.cos(angleTo),
							-2*speed*Math.sin(angleTo)
						);
						
						velocity3.Multiply((16 + 1*.5)/30);
						skullbaby.body.SetLinearVelocity(velocity3);
						
					}
					
					//enemy will always try to face hero
					//skullbabies are silly though, will sometimes do flips for fun
					skullbaby.rotation = 180/Math.PI*Math.tan(angleFrom);
				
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
//					particle.x += speedList[j].x;
//					particle.y += speedList[j].y;
					particle.rotation += .5;
				}
			}
			
		}
		
		private function gameOver():Boolean
		{
			
			if(skullbabyList.length==0){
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

		override public function destroy():void{
			timer.removeEventListener(TimerEvent.TIMER, throwAttack );
			_ce.stage.removeEventListener(MouseEvent.MOUSE_DOWN, touchStart);
			_ce.stage.removeEventListener(MouseEvent.MOUSE_UP, touchEnd);
			_ce.stage.removeEventListener(Event.ENTER_FRAME, enterFrame);
//			_ce.removeChild(zenBar);
//			_ce.removeChild(line);
			_ce.removeChildren();
			
			Assets.gameTextures["platform"].dispose();
			Assets.gameTextures["platform"] = null;
			
			super.destroy();
		}
	}
}