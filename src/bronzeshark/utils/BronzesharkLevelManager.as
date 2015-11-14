package bronzeshark.utils {
	import citrus.utils.LevelManager;

	/**
	 * This level manager takes the name of a class that matches the name of a 
	 * JSON file that must be embedded in the assets file
	 */
	public class BronzesharkLevelManager extends citrus.utils.LevelManager{
		
		public function BronzesharkLevelManager(ALevel:Class) {
			super(ALevel);
		}
	
		override public function gotoLevel(index:uint=0):void{
			
			currentLevel = ALevel(new levels[currentIndex](levels[currentIndex]));
				
			onLevelChanged.dispatch(currentLevel);
		}
	}
	
}