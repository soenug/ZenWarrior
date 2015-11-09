package
{
	
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	
	import citrus.view.starlingview.StarlingArt;
	
	public class Platform extends Actor
	{
		private var starlingart:StarlingArt;
		public function Platform(name:String, params:Object=null)
		{
			super(name, params);
		}
		
		override protected function defineBody():void{
			
			_bodyDef = new b2BodyDef();
			_bodyDef.position = new b2Vec2(_x,_y);
			_bodyDef.type =  b2Body.b2_staticBody;
		}
		
		override protected function createShape():void{
			var shape:b2PolygonShape = new b2PolygonShape();
			shape.SetAsBox(_width, _height);
			_shape = shape;
		}
		
		override protected function defineFixture():void{
			super.defineFixture();
			
			_fixtureDef.filter.categoryBits = BDVars.PLATFORM_MASK;
			_fixtureDef.filter.maskBits= BDVars.PLAYER_MASK;  
			_fixtureDef.isSensor = true;
		}
	}
}