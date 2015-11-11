package
{
	import flash.events.TimerEvent;
	import flash.geom.Point;
	import flash.utils.Timer;
	
	import Box2D.Collision.b2Manifold;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2ContactImpulse;
	import Box2D.Dynamics.b2Fixture;
	import Box2D.Dynamics.Contacts.b2Contact;
	
	import caurina.transitions.Tweener;
	
	import citrus.core.CitrusEngine;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.Box2DUtils;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	import citrus.view.starlingview.StarlingArt;
	
	import starling.filters.ColorMatrixFilter;

	
	public class Player extends Actor
	{
		private var _swing_fixture:b2Fixture;
		private var _swing_shape:b2PolygonShape;
		
		private var _slash_fixture:b2Fixture;
		private var _slash_shape:b2PolygonShape;
	
		private var _minSpeed:Number;
		private var _maxSpeed:Number;
		private var _currentSpeed:Number;
		
		
		//player states
		public const IDLE:Number = 0;
		public const WALK:Number = 1;
		public const RUN:Number = 2;
		public const SPRINT:Number = 3;
		public const DASH:Number = 4;
		public const SLASH:Number = 5;
		public const PIVOT:Number = 6;
		public const STRIKING:Number = 7;
		
		//player regions
		public const PRIMARY:Number = 0;
		public const SWORD_SLASH:Number = 1;
		public const SWORD_DASH:Number = 2;
		
		public const states:Array.<String> = ["idle","walk","run","sprint","dash","slash","pivot","striking"];
		public const regions:Array.<String>= ["player","slash","dash"];
		
		private var _walkspeed:Number;
		private var _runspeed:Number;
		private var _sprintspeed:Number;
		private var _lastState:Number;
		private var starlingart:StarlingArt;
		private var hurt:Boolean;
		private var colorFilter:ColorMatrixFilter;
		private var grounded:Boolean;
		private var timer:Timer;
		private var groundContacts:Array;
		
		public function Player(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			
			super(name, params);

			_walkspeed = maxSpeed*25;
			_runspeed = maxSpeed*.50;
			_sprintspeed = maxSpeed*.75;
			
			_beginContactCallEnabled = true;
			_endContactCallEnabled = true;
			
			_width = 1;
			_height = 1;
			
			_allianceCategory = BDVars.PLAYER_MASK;
			_allianceMask = BDVars.PLAYER_MASK;
			
			groundContacts = new Array();
			
			timer = new Timer(100,1);
			timer.addEventListener(TimerEvent.TIMER, startFallAnimation);
		}
		
		public function get walkspeed():Number
		{
			return _walkspeed;
		}

		public function set walkspeed(value:Number):void
		{
			_walkspeed = value;
		}

		public function get runspeed():Number
		{
			return _runspeed;
		}

		public function set runspeed(value:Number):void
		{
			_runspeed = value;
		}

		public function get sprintspeed():Number
		{
			return _sprintspeed;
		}

		public function set sprintspeed(value:Number):void
		{
			_sprintspeed = value;
		}

		public function get zen():Number
		{
			return currentHealth;
		}

		public function set zen(value:Number):void
		{
			currentHealth = value;
		}

		public function get currentSpeed():Number
		{
			return _currentSpeed;
		}

		public function set currentSpeed(value:Number):void
		{
			_currentSpeed = value;
		}

		public function get minSpeed():Number
		{
			return _minSpeed;
		}

		public function set minSpeed(value:Number):void
		{
			_minSpeed = value;
		}

		public function get maxSpeed():Number
		{
			return _maxSpeed;
		}

		public function set maxSpeed(value:Number):void
		{
			_maxSpeed = value;
		}

		override public function addPhysics():void {
			
			if (!_box2D)
				throw new Error("Cannot create a Box2DPhysicsObject when a Box2D object has not been added to the state.");
			
			defineBody();
			createBody();
			createShape();
			defineFixture();
			createFixture();
			defineJoint();
			createJoint();
		}
		
		override protected function defineBody():void{
			
			super.defineBody();
			_bodyDef = new b2BodyDef();
			_bodyDef.type = b2Body.b2_dynamicBody;
			_bodyDef.position = new b2Vec2(_x, _y);
			_bodyDef.angle = _rotation;
			_bodyDef.linearDamping = 10;
			_bodyDef.fixedRotation = true;
			_bodyDef.allowSleep = false;
			_bodyDef.userData = this;
	
		}
		
		override protected function createShape():void{
			
			//create primary fixture
			var offset:Point = new Point(0,0);
			var shape:b2PolygonShape = new b2PolygonShape();
			var radius:Number = 1;
			var angle:Number = 0;
			var vertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0 + offset.x,0 +  offset.y));
			for (var i:int = 0; i < 18; i++) {
				angle = i/16 * 2*Math.PI;
				vertices.push(new b2Vec2( radius * Math.cos(angle) +  offset.x, radius * Math.sin(angle) +  offset.y));
			}
			shape.SetAsVector(vertices,18);
			_shape = shape;
			
			//create dash region fixture
			radius = 1.5
			vertices = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0 +  offset.x,0+  offset.y));
			for (i = 0; i < 6; i++) {
				angle = i / 6.0 * .5* Math.PI - Math.PI/4;
				radius+=.3;
				vertices.push(new b2Vec2( radius * Math.cos(angle) +  offset.x, 1.2*radius * Math.sin(angle) +  offset.y));
			}
			_swing_shape = new b2PolygonShape();
			_swing_shape.SetAsVector(vertices,7);

			//create slash region fixture
			var length:Number = 2.2;
			var width:Number = .1;
			_slash_shape = new b2PolygonShape();
			_slash_shape.SetAsOrientedBox(length,width,new b2Vec2(length +  offset.x,width/2+  offset.y));
		}
		
		override protected function defineFixture():void{
				
			super.defineFixture();
			_fixtureDef.friction = 0;
			_fixtureDef.restitution = 0;
			_fixtureDef.density = 1;
			
		}
		
		override public function update(timeDelta:Number):void{
			super.update(timeDelta);
			updateState();
			updateAlpha();
			
			
			if(state==DASH){
				var target:Point = (_ce.state as StarlingGameState).totem;
				var velocity:b2Vec2 = new b2Vec2(target.x-x,target.y-y);
				body.SetLinearVelocity(velocity);
			}
			
			
			//this code allows the player to 
			//fly if he dashes continuously
			//will be used later to implement water-skipping
//			if(state==DASH && !grounded){
//				trace("Timer restarted because player is dashing" );
//				timer.reset();
//				timer.start();
//			}
		}
		
		protected function startFallAnimation(event:TimerEvent):void
		{
			//timer.removeEventListener(TimerEvent.TIMER, startFallAnimation);
			if(!grounded && state!=DASH){
				
				(_ce.state as StarlingGameState).controlsEnabled = false;
				
				var w:Number = starlingart.content.width;
				var h:Number = starlingart.content.height;
				if(starlingart){
					Tweener.addTween(starlingart.content,
						{
							alpha:0
							,x:0
							,y:0
							,width:1
							,height:1
							,time:4
							,onComplete: function func():void{ currentHealth = 0}
						}
						
					);
					Tweener.addTween(this,
						{
							currentHealth:0
							,time:4
						}
						
					);
				}
//				if(colorFilter){
//					colorFilter.reset();
//					colorFilter.tint(0xFF0000);
//				}
			}
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			//player's body. User data is set to a 
			//string indicating this
			_fixtureDef.userData= { name:"player", vulnerability:1, damage:0, recoil: 0, state:IDLE};
			_fixtureDef.filter.categoryBits = BDVars.PLAYER_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK + 
				BDVars.WALL_MASK + 
				BDVars.BULLET_MASK+ 
				BDVars.PLATFORM_MASK;
			_fixture = _body.CreateFixture(_fixtureDef);
		
			
			//dashing region
			_fixtureDef.userData = { name:"dash", vulnerability:0, damage:25, recoil: 0, state:DASH};
			_fixtureDef.shape = _swing_shape;
			_fixtureDef.filter.categoryBits = BDVars.SWORD_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK;
			_fixtureDef.isSensor = true;
			_swing_fixture = body.CreateFixture(_fixtureDef);
			
			//slashing region
			_fixtureDef.userData = { name:"slash", vulnerability:0, damage:100, recoil: 0, state:SLASH};
			_fixtureDef.shape = _slash_shape;
			_fixtureDef.filter.categoryBits = BDVars.SWORD_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK;
			_fixtureDef.isSensor = true;
			_slash_fixture = body.CreateFixture(_fixtureDef);
			
		}

		override public function handleBeginContact(contact:b2Contact):void{
	
			var collider:IBox2DPhysicsObject = Box2DUtils.CollisionGetOther(this, contact);
			
			if(collider is Ground){
				grounded = true;
				
				groundContacts.push(contact);
				trace("Timer stopped at ",timer.currentCount );
				timer.stop();
			}
			
	
//			trace(collider);
			if(collider is Skullbaby){
//				trace(" hey arnold");
				
				(collider as Skullbaby).setState(Skullbaby.ATTACK);
			
			}
			
		}
		override public function handleEndContact(contact:b2Contact):void{
			
			var collider:IBox2DPhysicsObject = Box2DUtils.CollisionGetOther(this, contact);
			if(collider is Ground){
				grounded = false;
				
				groundContacts.pop();
				
				if(groundContacts.length == 0){
					timer.reset();
					timer.start();
				}
				trace("Timer started at ",timer.currentCount );
//				
//				if(colorFilter){
//					colorFilter.reset();
//					colorFilter.tint(0x00FF00);
//				}
			}
		}
		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{
		
			var collider:IBox2DPhysicsObject = Box2DUtils.CollisionGetOther(this, contact);
			if(collider is Ground){
				
				trace("does presolve?");
				timer.stop();
				
//				(state == WALK || state == RUN || state ==SPRINT)){
//					state = IDLE;
			}
		}
	
		
		public function updateAlpha():void{
			
			if(starlingart){
				if(!colorFilter){
					starlingart.filter = colorFilter = new ColorMatrixFilter();
					colorFilter.adjustBrightness(1);
				}else{
//					colorFilter.reset();
//					colorFilter.tint(0x00FF00);
					if(hurt){
						starlingart.alpha = 0;
						hurt = false;
					}else{
						starlingart.alpha = 1;
					}
				}
				starlingart.alpha = currentHealth/maxHealth;
			}else{
				
				starlingart= (_ce.state.view.getArt(this) as StarlingArt);
			}
		}
		
		public function damage():void{
			hurt = true;
		}
		
		public function updateState():void
		{
			if(_state==_lastState){
				return;
			}
			
			switch(_state){
				case PIVOT:
					animation = Assets.HERO_PIVOT;
					break;
				case WALK:
					animation = Assets.HERO_WALK;
					break;
				case RUN:
					animation = Assets.HERO_RUN;
					break;
				case SPRINT:
					animation = Assets.HERO_SPRINT;
					break;
				case IDLE:
					animation = Assets.HERO_IDLE;
					break;
				case DASH:
					animation = Assets.HERO_DASH;
					break;
				case SLASH:
					animation = Assets.HERO_SLASH
					break;
				case STRIKING:
					//add delay before transitioning back
					Tweener.addTween(this, 
						{time: .4,
							onComplete: 
							function completed():void{
								animation = Assets.HERO_IDLE;
							}
						});	
					break;
				
			}
			
			//update previous state
			_lastState = _state;
		}
		
	}
	
	
}