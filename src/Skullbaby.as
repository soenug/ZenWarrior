package 
{

	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2Fixture;
	import Box2D.Dynamics.b2FixtureDef;
	
	import citrus.core.CitrusEngine;
	import citrus.physics.box2d.Box2D;
	import citrus.view.starlingview.StarlingArt;
	
	import starling.filters.ColorMatrixFilter;
	
	public class Skullbaby extends ZenEnemy
	{
		public static const ATTACK:Number = 0;
		public static const SLEEP:Number = 1;
		private var starlingart:StarlingArt;
		private var colorFilter:ColorMatrixFilter;;
		private var _id:Number;
		private var _sensor_shape:b2PolygonShape;
		private var _sensor_fixtureDef:b2FixtureDef;
		private var _sensor_fixture:b2Fixture;
		private var display:Boolean;
		
		public function Skullbaby(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
	
			super(Assets.ENEMY_SKULLBABY, params);
			
			state = SLEEP;
			_id = params.id;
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
		
		override protected function createShape():void{
			
			var shape:b2PolygonShape = new b2PolygonShape();
			var radius:Number = 1;
			var vertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0,0));
			for (var i:int = 0; i < 17; i++) {
				var angle:Number = i/16 * 2*Math.PI;
				vertices.push(new b2Vec2( radius * Math.cos(angle), radius * Math.sin(angle) ));
			}
			shape.SetAsVector(vertices,18);
			_shape = shape.Copy();
			
			shape = new b2PolygonShape();
			radius = 30;
			angle = 0;
			vertices = new Vector.<b2Vec2>();
			vertices.push(new b2Vec2(0,0));
			for (i = 0; i < 18; i++) {
				angle = i/16 * 2*Math.PI;
				vertices.push(new b2Vec2( radius * Math.cos(angle), radius * Math.sin(angle)));
			}
			shape.SetAsVector(vertices,18);
			_sensor_shape = shape;
		}
		
		override protected function defineFixture():void{
			
			super.defineFixture();
			_fixtureDef.friction = 0;
			_fixtureDef.restitution = 50;
			_fixtureDef = new b2FixtureDef();
			_fixtureDef.shape = _shape;
			_fixtureDef.density = 1;
			_fixtureDef.friction = 0.6;
			
			_sensor_fixtureDef = new b2FixtureDef();
			_sensor_fixtureDef.shape = _sensor_shape;
			_sensor_fixtureDef.isSensor = true;
			_sensor_fixtureDef.filter.categoryBits = BDVars.ENEMY_MASK;
			_sensor_fixtureDef.filter.maskBits = BDVars.PLAYER_MASK 
			
		}
		
		override public function update(timeDelta:Number):void{
			super.update(timeDelta);
			if(state==ATTACK){
				_body.DestroyFixture(_sensor_fixture);
			}
			
			if(starlingart){
				if(!colorFilter){
					starlingart.filter = colorFilter = new ColorMatrixFilter();
				}else{
					if(display){
						colorFilter.reset();
						colorFilter.tint(0xff00ff);
					}else{
						colorFilter.reset();
					}
				}
			}else{
				
				starlingart= (_ce.state.view.getArt(this) as StarlingArt);
			}
			
		}
		
		override protected function createFixture():void{
			
			super.createFixture();
			
			//data pair indicating how much damage this
			//fixture recieves and deals respectively
			//receives 100% damage and deals 0 damage
			_fixtureDef.userData = { name:"skullbaby", vulnerability:1, damage:0, recoil:0, state:ATTACK};
			_fixture = _body.CreateFixture(_fixtureDef);
			
			_sensor_fixture = _body.CreateFixture(_sensor_fixtureDef);
		}
		
		public function setState(stateNew:Number):void
		{
			_state = stateNew;
		}
		
		public function displayAttack():void
		{
			display = true;
		}
		
		public function displayWait():void
		{
			display = false;
		}
	}	
}