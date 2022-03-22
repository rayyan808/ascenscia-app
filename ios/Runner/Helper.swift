
class Helper { 
    /*
    var sampleWindow : [Double] = [];
    var sampleWindowLimit: Int = 4;
    var indexPointer: Int = 0;
    /*================ HELPER FUNCTIONS FOR AUDIO ANALYSIS ============*/
    /* Computes the average value of the current window index */
    func simpleMovingAverage() throws -> Double {
        if(sampleWindow == nil) throw;

        var k: Int = sampleWindow.count;
        var n: Int = k;
        var summation: Double = 0.0;
        for(var i = 0; i < sampleWindowLimit; i++){
            summation += sampleWindow[i];
        }
        summation = summation / k;
        return summation;
    }
    /*  Input: Peak Power of the Microphone Channel
        Returns: The result of applying a Low-Pass Filter to the Microphone Metrics */
    func applyLowPassFilter(peakPower: Float) throws -> Double {
        let ALPHA: Double = 0.05      
        let peakPowerForChannel = pow(Double(10), 0.05 * Double(peakPower))
        var lowPassResults: Double = 0.0
        lowPassResults = ALPHA * peakPowerForChannel + (1.0 - ALPHA) * lowPassResults
        print("lowPassResult: " + lowPassResults.description)
        return lowPassResults;
    }
    /* A circular queue system ensures a Time & Memory Complexity friendly management
    of the Moving Sample Window Array */
    func pushCircularQueue(value: Double) throws -> Void {
        //Use Modular Append once the initial window threshold has been crossed
        if(sampleWindow.count > sampleWindowLimit){
            //Update indexPointer value
            indexPointer = (indexPointer + 1) % sampleWindowLimit;
            sampleWindow.insert(value, at: indexPointer);
        } else {
            //Add Sequentially to Array 
            sampleWindow.append(value);
        }
    }
*/
} 