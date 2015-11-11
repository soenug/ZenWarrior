package 
{

	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	import Box2D.Dynamics.b2FixtureDef;
	
	import citrus.core.CitrusEngine;
	import citrus.physics.box2d.Box2D;
	import citrus.view.starlingview.StarlingArt;
	
	import starling.filters.ColorMatrixFilter;
	
	public class Skullbaby extends ZenEnemy
	{
		private const ATTACK:Number = 0;
		private var starlingart:StarlingArt;
		private var colorFilter:ColorMatrixFilter;;
		private var _id:Number;
		
		public function Skullbaby(name:String, params:Object=null)
		{
			_ce = CitrusEngine.getInstance();
			_box2D = _ce.state.getFirstObjectByType(Box2D) as Box2D;
		
			super(name, params);
			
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
		
		override public function update(timeDelta:Number):void{
			
			if(starlingart){
				if(!colorFilter){
					starlingart.filter = colorFilter = new ColorMatrixFilter();
				}else{
					//to get R,G,B shift left by 16, 8, 4 bits respectively
					var color:Number;
					switch(_id){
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
					if(_ghost){
						colorFilter.reset();
						colorFilter.tint(color,.2);
					}else{
						colorFilter.reset();
						colorFilter.tint(color,1);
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
			
		}
	}	
}