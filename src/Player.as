package
{
	import flash.display.Sprite;
	import flash.geom.Point;
	import citrus.view.spriteview.SpriteArt;
	import Box2D.Collision.b2Manifold;
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Mat22;
	import Box2D.Common.Math.b2Transform;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2ContactImpulse;
	import Box2D.Dynamics.b2Fixture;
	import Box2D.Dynamics.b2FixtureDef;
	import Box2D.Dynamics.Contacts.b2Contact;
	import Box2D.Dynamics.Joints.b2JointDef;
	import Box2D.Dynamics.Joints.b2RevoluteJoint;
	import Box2D.Dynamics.Joints.b2RevoluteJointDef;
	import citrus.view.starlingview.StarlingArt;
	import starling.filters.*;
	import citrus.core.CitrusEngine;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.platformer.awayphysics.Hero;
	import citrus.physics.PhysicsCollisionCategories;
	import citrus.physics.box2d;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	import citrus.view.ISpriteView;
	import citrus.view.spriteview.SpriteView;
	import citrus.view.starlingview.AnimationSequence;
	
	import starling.display.Image;
	import starling.textures.Texture;
	import starling.textures.TextureAtlas;

	public class Player extends Box2DPhysicsObject
	{
		
		//value to offset underlying physics object size 
		//positive numbers increase forgiveness while
		//negative numbers decrease forgiveness
		private var collisionForgiveness:Number = .8;
		
		private var _swing_fixture:b2Fixture;
		private var _swing_shape:b2PolygonShape;
		
		private var _slash_fixture:b2Fixture;
		private var _slash_shape:b2PolygonShape;
	
		private var _minSpeed:Number;
		private var _maxSpeed:Number;
		private var _currentSpeed:Number;
		private var _state:Number;
		private var _zenRegen:Number;
		private var _zen:Number;
		private var _zenModifier:Number;
		
		public var l:Number = 0;
		public const STILL:Number = l++;
		public const WALK:Number = l++;
		public const RUN:Number = l++;
		public const SPRINT:Number = l++;
		public const DASH_WEAK:Number = l++;
		public const DASH_STRONG:Number = l++;
		public const PLAYER:Number = l++;
		public const ROTATE:Number = l++;
		
		public const states:Array.<String> = ["idle","walk","run","sprint","dash","slash","player","rotate"];
		
		public const STILL_IMAGE:Image = new Image(Assets.getTexture("DummySprite"));
		public  const DASH_STRONG_IMAGE:Image = new Image(Assets.getTexture("DashStrong"));
		public  const DASH_WEAK_IMAGE:Image = new Image(Assets.getTexture("DashWeak"));
		
		public  const STILL_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_still_ghost"));
		public  const DASH_STRONG_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_strong_ghost"));
		public  const DASH_WEAK_IMAGE_GHOST:Image = new Image(Assets.getTexture("hero_quick_ghost"));
		
		private var _walkspeed:Number;
		private var _runspeed:Number;
		private var _sprintspeed:Number;
		private var _lastState:Number;
		private var starlingart:StarlingArt;
		private var hurt:Boolean;
		private var colorFilter:ColorMatrixFilter;
		
		
		public function Player(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			
			var ta:TextureAtlas = Assets.getAtlas();
			var heroSequence:AnimationSequence = new AnimationSequence(ta, ["mc_idle","mc_walk","mc_run","mc_sprint","mc_rotate","mc_ghost_dash","mc_dash","mc_slash"],"mc_idle",60,false);
			
			super(name, params);

			_walkspeed = maxSpeed*25;
			_runspeed = maxSpeed*.50;
			_sprintspeed = maxSpeed*.75;
			_view = heroSequence;
			_width = 1;
			_height = 1;
		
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

		public function get zenModifier():Number
		{
			return _zenModifier;
		}

		public function set zenModifier(value:Number):void
		{
			_zenModifier = value;
		}

		public function get zen():Number
		{
			return _zen;
		}

		public function set zen(value:Number):void
		{
			_zen = value;
		}

		public function get zenRegen():Number
		{
			return _zenRegen;
		}

		public function set zenRegen(value:Number):void
		{
			_zenRegen = value;
		}

		public function get state():Number
		{
			return _state;
		}

		public function set state(value:Number):void
		{
			_state = value;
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
			
			//Override these to customize your Box2D initialization. Things must be done in this order.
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
			_bodyDef.linearDamping = .1;
			_bodyDef.fixedRotation = true;
			_bodyDef.allowSleep = false;
	
			
		}
		
//		override protected function createBody():void{
//			
//			super.createBody();
//		}
		
		
		override protected function createShape():void{
			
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
			
			radius = 1
			vertices = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0 +  offset.x,0+  offset.y));
			for (i = 0; i < 6; i++) {
				angle = i / 6.0 * .5* Math.PI - Math.PI/4;
				radius+=.3;
				vertices.push(new b2Vec2( radius * Math.cos(angle) +  offset.x, 1.2*radius * Math.sin(angle) +  offset.y));
			}
			_swing_shape = new b2PolygonShape();
			_swing_shape.SetAsVector(vertices,7);

			
			var length:Number = 1.5;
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
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			
			//player's body. User data is set to a 
			//data pair indicating how much damage this
			//fixture recieves and deals respectively
			//receives 100% damage and deals 0 damage
			//_fixtureDef.userData = PLAYER;
			_fixtureDef.userData= PLAYER;
			_fixtureDef.filter.categoryBits = BDVars.PLAYER_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK + BDVars.WALL_MASK + BDVars.BULLET_MASK;
			_fixture = _body.CreateFixture(_fixtureDef);
			
			//swing silhouette receives 0% damage and deals 100 damage
			_fixtureDef.shape = _swing_shape;
			_fixtureDef.userData = DASH_WEAK;
			_fixtureDef.filter.categoryBits = BDVars.SWORD_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK;
			_swing_fixture = body.CreateFixture(_fixtureDef);
			
			//slash silhouette receives 0% damage and deals 150 damage
			_fixtureDef.shape = _slash_shape;
			_fixtureDef.userData = DASH_STRONG;
			_fixtureDef.filter.categoryBits = BDVars.SWORD_MASK;
			_fixtureDef.filter.maskBits = BDVars.ENEMY_MASK;
			_slash_fixture = body.CreateFixture(_fixtureDef);
			
		}
		
		//override protected function defineJoint():void{}
		//override protected function createJoint():void{}
		override public function handleBeginContact(contact:b2Contact):void{}
		override public function handleEndContact(contact:b2Contact):void{}
		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{}
		
		public function attack(type:String):void
		{
			
		}
		
		public function updateAlpha():void{
			
			if(starlingart){
				if(!colorFilter){
					starlingart.filter = colorFilter = new ColorMatrixFilter();
				}else{
					if(hurt){
						colorFilter.adjustBrightness(1);
						hurt = false;
					}else{
						colorFilter.reset();
					}
				}
				starlingart.alpha = zen/100;
			}else{
				
				starlingart= (_ce.state.view.getArt(this) as StarlingArt);
			}
		}
		
		public function updateZen():void
		{
			zen+=zenRegen*zenModifier;
			if(zen>100)
				zen=100;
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
				case ROTATE:
					animation = "mc_rotate";
					break;
				case WALK:
					animation = "mc_walk";
					break;
				case RUN:
					animation = "mc_run";
					break;
				case SPRINT:
					animation = "mc_sprint";
					break;
				case STILL:
					animation = "mc_idle";
					break;
				case DASH_WEAK:
					animation = "mc_dash";
					break;
				case DASH_STRONG:
					animation = "mc_slash";
					break;
			}
			
			//update previous state
			_lastState = _state;
		}
	}
	
	
}