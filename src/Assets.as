package
{
	import flash.display.Bitmap;
	import flash.display.BitmapData;
	import flash.display.Shape;
	import flash.geom.ColorTransform;
	import flash.geom.Point;
	import flash.utils.Dictionary;
	import flash.utils.getQualifiedClassName;
	
	import citrus.core.CitrusObject;
	import citrus.objects.CitrusSprite;
	import citrus.view.starlingview.AnimationSequence;
	
	import starling.display.Image;
	import starling.display.materials.FlatColorMaterial;
	import starling.display.materials.IMaterial;
	import starling.textures.Texture;
	import starling.textures.TextureAtlas;
	import starling.display.materials.StandardMaterial;


	public class Assets
	{
		[Embed(source="../media/graphics/menu/menu_bg.png")]
		public static const MenuBg:Class;
		
//		[Embed(source="../levels/level1.swf")]
//		public static const Level1:Class
		
		[Embed(source="../media/graphics/sprites.png")]
		public static const spritesPNG:Class;
		
		[Embed(source="../media/graphics/ground.png")]
		public static const ground:Class;
		
		[Embed(source="../media/graphics/rock.png")]
		public static const rock:Class;
		
		[Embed(source="../media/graphics/sprites.xml", mimeType="application/octet-stream")]
		public static const spritesXML:Class;
		
//		[Embed(source="../media/fonts/zenzai_itacha/zenzai_itacha.tff",fontName = "zen",mimeType = "application/x-font",
//        advancedAntiAliasing="true",
//        embedAsCFF="false")]
//		public static const zenzaiTTF:Class;
		
		[Embed(source="../levels/level1.json", mimeType="application/octet-stream")]
		private static const Level1:Class;
		
		[Embed(source="../levels/testlevel.json", mimeType="application/octet-stream")]
		private static const TestLevel:Class;
		
//		public static var BMPData:Vector.<Object> = new Vector.<Object>();
		private static var JSONAssets:Dictionary = new Dictionary();
		public static var gameTextures:Dictionary = new Dictionary();
		private static var gameTextureAtlas:TextureAtlas;
		
		//LIST ALL STRINGS HERE
		public static const HEALTH_DISPLAY:String = "HEALTH:  ";
		public static const COUNT_DISPLAY:String = "COUNT:  ";
		
		//ASSET HELPERS
		public static const DIE:String = "_die";
		public static const IDLE:String = "_idle";
		public static const ASSETS:String = "_assets";
		
		//LIST OF ALL TEXTURE NAMES HERE
		public static const HERO:String = "hero";
		public static const HERO_IDLE:String = "hero_idle";
		public static const HERO_WALK:String = "hero_walk";
		public static const HERO_RUN:String = "hero_run";
		public static const HERO_SPRINT:String = "hero_sprint";
		public static const HERO_PIVOT:String = "hero_pivot";
		public static const GHOST_DASH:String = "ghost_dash";
		public static const HERO_DASH:String = "hero_dash";
		public static const HERO_SLASH:String = "hero_slash";
		
		public static const ENEMY_SKULLBABY:String = "enemy_skullbaby";
		public static const ENEMY_SKULLBABY_IDLE:String = "enemy_skullbaby_idle";
		public static const ENEMY_SKULLBABY_DIE:String = "enemy_skullbaby_die";
		
		public static const ENEMY_BULLET:String = "enemy_bullet";
		public static const ENEMY_BULLET_IDLE:String = "enemy_bullet_idle";
		
		public static const WALL:String = "wall";
		public static const WALL_IDLE:String = "wall_idle";
		
		public static const ROCK:String = "rock";
		public static const ROCK_IDLE:String = "rock_idle";
		
		public static const GROUND:String = "ground";
		
		//ALL ANIMATIONS DEFINED HERE
		public static const ANIMATIONS:Object = {
			hero:
				[HERO_WALK,HERO_IDLE,HERO_RUN,HERO_SPRINT,
					HERO_PIVOT,GHOST_DASH,HERO_DASH,HERO_SLASH
					,HERO+DIE],
			enemy_skullbaby:
				[ENEMY_SKULLBABY_IDLE,ENEMY_SKULLBABY_DIE],
			enemy_bullet:
				[ENEMY_BULLET_IDLE,ENEMY_BULLET+DIE],
			wall:
				[WALL+IDLE],
			ground:
				[GROUND+IDLE],
			rock:
				[ROCK+IDLE],
			loop:
				[HERO_WALK,HERO_RUN,HERO_SPRINT,HERO_PIVOT]
		};
		
		public static var GRAY_COLOR_MATERIAL:IMaterial = new FlatColorMaterial(0x888888);
		public static var STANDARD_MATERIAL:StandardMaterial = new StandardMaterial();;
		
		public static function getTexture(name:String):Texture{
			if(gameTextures[name] == undefined){
				try{
					var bitmap:Bitmap = new Assets[name]();
					gameTextures[name] = Texture.fromBitmap(bitmap);
				}catch(err:Error){
					//instantiation on non-constructor
					if(err.errorID==1007){
						return null;
					}else{
						throw err;
					}
				}
				
			}
			return gameTextures[name];
		}
		
		public static function getAnimation(name:String):Array{
			return ANIMATIONS[name];
		}
		
		public static function getAtlas():TextureAtlas{
			if(gameTextureAtlas == null){
				var texture:Texture = getTexture("spritesPNG");
				var xml:XML = XML(new spritesXML());
				gameTextureAtlas = new TextureAtlas(texture,xml);
			}
			return gameTextureAtlas;
		}
		
		public static function getJSON(name:Object):String{
			if(JSONAssets[name] == undefined){
//				trace(name);
				var className:String = getQualifiedClassName(name);
//				trace(className);
				var json:String = String(new Assets[className]());
				JSONAssets[name] = json;
			}
			return JSONAssets[name];
		}
		
		public static function getAnimationSequence(name:String):AnimationSequence{
			return new AnimationSequence(
				getAtlas(), 
				ANIMATIONS[name],
				name+IDLE,
				60,
				false);
		}
		
		public static function getView(name:String):*{
		
			var view:*;
			
			if(view = getTexture(name)){
				
				trace("Created Texture view with",name);
				return view;
				
			}else if(view = getAnimationSequence(name)){
				
//				trace("Created AnimationSequence view with",name);
				return view;
				
			}else
				
				throw new Error("Could not create view");
		}
	
		public static function destroyAssets():void{
//			for each(var texture:Texture in gameTextures){
//				if(texture)
//					texture.dispose();
//			}
		}
	}
	
}