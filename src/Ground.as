package
{
	
	import Box2D.Collision.Shapes.b2CircleShape;
	import Box2D.Collision.Shapes.b2MassData;
	import Box2D.Collision.Shapes.b2PolygonShape;
	import Box2D.Collision.Shapes.b2Shape;
	import Box2D.Common.Math.b2Vec2;
	import Box2D.Dynamics.b2Body;
	import Box2D.Dynamics.b2BodyDef;
	
	import citrus.objects.Box2DPhysicsObject;
	import citrus.objects.CitrusSprite;
	import citrus.objects.rube.IRubeObject;
	import citrus.view.starlingview.StarlingArt;
	import flash.utils.getQualifiedClassName;
	import starling.display.Sprite;
	import citrus.view.spriteview.SpriteArt;
	import starling.textures.SubTexture;
	
	public class Ground extends Box2DPhysicsObject implements IRubeObject
	{
		protected var oBody:Object;
		private var starlingart:StarlingArt;
		
		public function Ground(name:String, params:Object=null, oBody:Object=null)
		{
//			params.group = BDVars.LEVEL1;
			super(name, params);
			
			if ( params && params.x ) this.x = params.x * _box2D.scale;
			if ( params && params.y ) this.y = -params.y * _box2D.scale;
			//-------------------------------------------------------
			this.oBody = oBody;
//			_view = Assets.getTexture(Assets.GROUND);
//			trace(getQualifiedClassName(_view));
//			(_view as SubTexture). = 10;
			
		}
		
		override protected function defineBody():void{
			super.defineBody();
			
			_bodyDef = new b2BodyDef();
			_bodyDef.position = new b2Vec2(_x,_y);
			_bodyDef.type = oBody.type;
			_bodyDef.userData = this;
		}
		
		override protected function createBody():void
		{
			//-------------------------------------------------------
			super.createBody();
			//-------------------------------------------------------
			if ( oBody["massData-center"] )
			{
				var massData:b2MassData = new b2MassData();
				massData.center         = new b2Vec2( oBody["massData-center"].x, oBody["massData-center"].y );
				massData.I              = oBody["massData-I"];
				massData.mass           = oBody["massData-mass"];
				_body.SetMassData( massData );
			}
			//-------------------------------------------------------
			if ( !oBody.awake ) _body.SetAwake( false );
			//-------------------------------------------------------
			if ( oBody.active        != undefined ) _body.SetActive( false );
			if ( oBody.allowSleep    != undefined ) _body.SetSleepingAllowed( false );
			if ( oBody.bullet        != undefined ) _body.SetBullet( true );
			if ( oBody.fixedRotation != undefined ) _body.SetFixedRotation( true );
			//-------------------------------------------------------
			if ( oBody.linearDamping )       _body.SetLinearDamping( oBody.linearDamping );
			if ( oBody.angularDamping )      _body.SetAngularDamping( oBody.angularDamping );
			if ( oBody.angle > 0 )           _body.SetAngle( -oBody.angle );
			if ( oBody.angularVelocity > 0 ) _body.SetAngularVelocity( oBody.angularVelocity );
			//-------------------------------------------------------
			if ( !(oBody.linearVelocity  is Number) ) _body.SetLinearVelocity( new b2Vec2( oBody.linearVelocity.x, oBody.linearVelocity.y ) );	
		}
		
		protected function createVertices( vertices:Object ):Vector.<b2Vec2> 
		{
			var vVertices:Vector.<b2Vec2> = new Vector.<b2Vec2>();
			var aVerticesX:Array = counterClockWise( vertices.x );
			var aVerticesY:Array = counterClockWise( vertices.y );
			//-------------------------------------------------------
			var max:int = aVerticesX.length;
			//-------------------------------------------------------
			for ( var i:int = 0; i < max; i++ ) 
			{
				vVertices.push( new b2Vec2( aVerticesX[i], -aVerticesY[i] ) );
			}
			//-------------------------------------------------------
			return vVertices;
		}
		
		protected function counterClockWise( aRegular:Array ):Array
		{
			var originPoint:Number = aRegular.splice(0, 1 )
			var aReversed:Array    = aRegular.reverse();
			//-------------------------------------------------------
			aReversed.unshift( originPoint );
			//-------------------------------------------------------
			return aReversed;
		}
		
//		override protected function createShape():void{
//			super.createShape();
//			
//			var shape:b2PolygonShape = new b2PolygonShape();
//			shape.SetAsBox(_width, _height);
//			_shape = shape;
//		}
		
//		override protected function defineFixture():void{
//			super.defineFixture();
//			
//			_fixtureDef.userData = { name:Assets.WALL, vulnerability:0, damage:0, recoil: 0, state:Assets.WALL};
//			_fixtureDef.filter.categoryBits = BDVars.PLATFORM_MASK;
//			_fixtureDef.filter.maskBits= BDVars.PLAYER_MASK;  
//			_fixtureDef.isSensor = true;
//		}
		
		override protected function defineFixture():void 
		{
			//-------------------------------------------------------
			super.defineFixture();
			//-------------------------------------------------------
			var oFixture:Object;
			var shape:b2Shape;
			var max:int = oBody.fixture.length;
			//-------------------------------------------------------
			for ( var i:int = 0; i < max; i++ ) 
			{
				oFixture = oBody.fixture[i];
				//---------------------------------------------------
				_fixtureDef.density   = oFixture.density;
				_fixtureDef.friction  = oFixture.friction;
				_fixtureDef.filter.categoryBits = BDVars.PLATFORM_MASK;
				_fixtureDef.filter.maskBits = BDVars.PLAYER_MASK;
				//---------------------------------------------------
				if ( oFixture.restitution ) _fixtureDef.restitution = oFixture.restitution;
				if ( oFixture.sensor )      _fixtureDef.isSensor    = oFixture.sensor;
				//---------------------------------------------------
				if ( oFixture["filter-categoryBits"] ) _fixtureDef.filter.categoryBits = oFixture["filter-categoryBits"];
				if ( oFixture["filter-groupIndex"] )   _fixtureDef.filter.groupIndex   = oFixture["filter-groupIndex"];
				if ( oFixture["filter-maskBits"] )     _fixtureDef.filter.maskBits     = oFixture["filter-maskBits"];
				//---------------------------------------------------
				if ( oFixture.polygon )
				{
					shape                         = new b2PolygonShape();
					var vVertices:Vector.<b2Vec2> = createVertices( oFixture.polygon.vertices );
					//-----------------------------------------------
					(shape as b2PolygonShape).SetAsVector( vVertices, vVertices.length );
					
				}
				else if ( oFixture.circle )
				{
					shape = new b2CircleShape( oFixture.circle.radius );	
					if( !(oFixture.circle.center is Number) ) (shape as b2CircleShape).SetLocalPosition( new b2Vec2( oFixture.circle.center.x, oFixture.circle.center.y ) );
				}
				else
				{
					throw( new Error( "Shape not included!" ) );
				}
				//---------------------------------------------------
				_fixtureDef.shape = shape;
				_body.CreateFixture( _fixtureDef );		
			}	
		}
	}
}