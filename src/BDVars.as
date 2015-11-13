package
{
	public class BDVars
	{
		public static const NONE_MASK:uint =		1 << 0; //gaurentees will collide with nothing, no object includes this category in its bit mask
		public static const PLAYER_MASK:uint = 		1 << 1; 
		public static const SWORD_MASK:uint = 		1 << 2;
		public static const ENEMY_MASK:uint =		1 << 3;
		public static const WALL_MASK:uint =		1 << 4;
		public static const BULLET_MASK:uint =		1 << 5;
		public static const PLATFORM_MASK:uint =		1 << 6;
		
	}
}