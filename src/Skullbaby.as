package 
{

	import flash.geom.Point;
	import starling.events.Event;
	import starling.events.EnterFrameEvent;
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
	import Box2D.Dynamics.Joints.b2WeldJoint;
	import Box2D.Dynamics.Joints.b2WeldJointDef;
	
	import citrus.core.CitrusEngine;
	import citrus.events.CitrusEvent;
	import citrus.objects.Box2DPhysicsObject;
	import citrus.physics.PhysicsCollisionCategories;
	import citrus.physics.box2d;
	import citrus.physics.box2d.Box2D;
	import citrus.physics.box2d.IBox2DPhysicsObject;
	import citrus.view.ISpriteView;
	import citrus.view.starlingview.AnimationSequence;
	import citrus.view.starlingview.StarlingArt;
	
	import starling.display.Image;
	import starling.filters.ColorMatrixFilter;
	import flash.utils.Dictionary;
	
	public class Skullbaby extends Enemy
	{
		private const ATTACK:Number = 0;
		private var starlingart:StarlingArt;
		public var scheduledForDeath:Boolean;
		
		public function Skullbaby(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
			
			super(name, params);
			_maxHealth = 100;
			_currentHealth = _maxHealth;
			_view = new AnimationSequence(
				Assets.getAtlas(), 
				Assets.ENEMY_SKULLBABY_ASSETS,
				Assets.ENEMY_SKULLBABY_IDLE,
				60,false);
			_width = 1;
			_height = 1;
			
			(_view as AnimationSequence).onAnimationComplete.add(onAnimationOver);
			
		}
		
		protected function onAnimationOver(name:String):void
		{
			trace("the",name,"animation just completed.");
			if(name==Assets.ENEMY_SKULLBABY_DIE)
				kill = true;
		}	
		
		override protected function triggerDeathAnimation():void{
			
			scheduledForDeath = true;
			
			
			animation = Assets.ENEMY_SKULLBABY_DIE;
			
			if(starlingart){
				starlingart.x += (96-64)/2;
				starlingart.y += (96-64)/2;
			}else{
				starlingart= (_ce.state.view.getArt(this) as StarlingArt);
			}
			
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
			_bodyDef.angle = 0;
			_bodyDef.allowSleep = false;
		}
		
//		override protected function createBody():void{
//			
//			super.createBody();
//		}
		
		
		override protected function createShape():void{
			
			var shape:b2PolygonShape = new b2PolygonShape();
			var radius:Number = 1;
			var vertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0,0));
			for (var i:int = 0; i < 18; i++) {
				var angle:Number = i/16 * 2*Math.PI;
				vertices.push(new b2Vec2( radius * Math.cos(angle), radius * Math.sin(angle) ));
			}
			shape.SetAsVector(vertices,18);
			
			_shape = shape;
			
		}
		
		override protected function defineFixture():void{
			
			super.defineFixture();
			_fixtureDef.friction = 0;
			_fixtureDef.restitution = 50;
			_fixtureDef = new b2FixtureDef();
			_fixtureDef.shape = _shape;
			_fixtureDef.density = 1;
			_fixtureDef.friction = 0.6;
			
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			//data pair indicating how much damage this
			//fixture recieves and deals respectively
			//receives 100% damage and deals 0 damage
			_fixtureDef.userData = { name:"skullbaby", vulnerability:1, damage:0, recoil:0, state:ATTACK};
			_fixture = _body.CreateFixture(_fixtureDef);
			
		}
		
	
//		override protected function defineJoint():void{}
//		override protected function createJoint():void{}
		
//		override public function handleBeginContact(contact:b2Contact):void{}
//		override public function handleEndContact(contact:b2Contact):void{}
//		override public function handlePostSolve(contact:b2Contact, impulse:b2ContactImpulse):void{}
//		override public function handlePreSolve(contact:b2Contact, oldManifold:b2Manifold):void{}

	}
	
	
}