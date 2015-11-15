package bronzeshark.utils {
	import citrus.utils.LevelManager;

	/**
	 * This level manager takes the name of a class that matches the name of a 
	 * JSON file that must be embedded in the assets file
	 */
	public class BronzesharkLevelManager extends citrus.utils.LevelManager{
		
		protected var _currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks:Number;
		
		public function BronzesharkLevelManager(ALevel:Class) {
			super(ALevel);
			currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks = currentIndex;
//			currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks = 1;
		}
	
		override public function gotoLevel(index:uint=0):void{
			
			if(index>levels.length){
				trace("get that shit outta here");
				return;
			}
			
			if (index != 0)
				currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks = index - 1;
			
			currentLevel = ALevel(
				new levels[currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks]
				(levels[currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks]));
				
			onLevelChanged.dispatch(currentLevel);
		}
		
		override public function nextLevel():void {
			
			if (currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks < levels.length - 1) {
				++currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks;
			}
			
			gotoLevel();
		}
		
		override public function prevLevel():void {
			
			if (currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks > 0) {
				--currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks;
			}
			
			gotoLevel();
		}
		
		override public function get currentIndex():uint
		{
			return currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks;
		}

		public function get currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks():Number
		{
			return _currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks;
		}

		public function set currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks(value:Number):void
		{
			_currentIndexThatIsntFuckingPrivateAndGayAssReadOnlyYouDickWadFucks = value;
		}

	}
	
}