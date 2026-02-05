/**
 * PoemGenerator - An Apex class that generates poems
 * This class is invocable from Flows for Agentforce actions
 */
public with sharing class PoemGenerator {
    
    /**
     * Request class for poem generation
     */
    public class PoemRequest {
        @InvocableVariable(label='Topic' description='The topic for the poem' required=false)
        public String topic;

        @InvocableVariable(label='Style' description='The style of poem (haiku, sonnet, free verse, etc.)' required=false)
        public String style;

        @InvocableVariable(label='Inspiration' description='Optional inspiration from web search' required=false)
        public String inspiration;
    }
    
    /**
     * Response class for poem generation
     */
    public class PoemResponse {
        @InvocableVariable(label='Poem' description='The generated poem')
        public String poem;
    }
    
    /**
     * Generate a poem based on the given parameters
     * This method is invocable from Flows
     */
    @InvocableMethod(label='Generate Poem' description='Generates a poem based on topic and style')
    public static List<PoemResponse> generatePoem(List<PoemRequest> requests) {
        List<PoemResponse> responses = new List<PoemResponse>();

        for (PoemRequest request : requests) {
            PoemResponse response = new PoemResponse();
            String topic = String.isBlank(request.topic) ? 'life' : request.topic;
            String style = String.isBlank(request.style) ? 'free verse' : request.style.toLowerCase();
            String inspiration = request.inspiration;

            response.poem = createPoem(topic, style, inspiration);
            responses.add(response);
        }

        return responses;
    }
    
    /**
     * Create a poem based on topic and style
     */
    private static String createPoem(String topic, String style, String inspiration) {
        // If inspiration is provided, use enhanced generation
        if (String.isNotBlank(inspiration)) {
            return createPoemWithInspiration(topic, style, inspiration);
        }

        // Original logic
        if (style == 'haiku') {
            return generateHaiku(topic);
        } else if (style == 'sonnet') {
            return generateSonnet(topic);
        } else if (style == 'acrostic') {
            return generateAcrostic(topic);
        } else {
            return generateFreeVerse(topic);
        }
    }

    /**
     * Create a poem with inspiration from web search
     */
    private static String createPoemWithInspiration(String topic, String style, String inspiration) {
        // Use inspiration to enhance the poem
        String basePoem = createPoem(topic, style, null);
        return '--- Inspired by web search ---\n' + inspiration + '\n\n' + basePoem;
    }
    
    /**
     * Generate a Haiku (5-7-5 syllables)
     */
    private static String generateHaiku(String topic) {
        return 'On ' + topic + ' so bright,\nNature whispers in the wind,\nPeace finds us today.';
    }
    
    /**
     * Generate a Sonnet-style poem
     */
    private static String generateSonnet(String topic) {
        return 'When I think of ' + topic + ', my heart takes flight,\nA wonder that transcends the day and night.\nIn every moment, in every space,\n' + topic + ' brings a smile upon my face.\n\nLike gentle waves upon a shore at sea,\nOr morning dew on leaves of every tree.\nThe beauty of ' + topic + ' shines so true,\nA blessing meant for me and also you.\n\nSo let us celebrate this gift we share,\nAnd show the world how much we really care.';
    }
    
    /**
     * Generate an Acrostic poem
     */
    private static String generateAcrostic(String topic) {
        String cleanTopic = topic.replaceAll('[^a-zA-Z]', '').toUpperCase();
        String poem = '';
        
        String[] descriptions = new String[] {
            'Beautiful wonder to behold',
            'Amazing in every way',
            'Captivating hearts and minds',
            'Delightful in every sense',
            'Eternal in its essence',
            'Forever in our thoughts',
            'Graceful beyond measure',
            'Healing to the soul',
            'Inspiring all who see',
            'Joyful in its being',
            'Kindness flows from it',
            'Love embodied here',
            'Magical in every way',
            'Noble and pure',
            'Outstanding in every way',
            'Precious beyond words',
            'Quiet strength within',
            'Radiant and bright',
            'Serene and calm',
            'Timeless in beauty',
            'Unique and special',
            'Vibrant and alive',
            'Wonderful to behold',
            'Xtraordinary in all ways',
            'Yearning to be free',
            'Zestful and full of life'
        };
        
        Integer index = 0;
        for (Integer i = 0; i < cleanTopic.length(); i++) {
            String letter = cleanTopic.substring(i, i+1);
            // Check if letter is alphabetic using regex pattern matching
            if (Pattern.matches('[A-Z]', letter)) {
                Integer descIndex = Math.mod(index, descriptions.size());
                poem += letter + ': ' + descriptions[descIndex] + '\n';
                index++;
            }
        }
        
        return poem;
    }
    
    /**
     * Generate a Free Verse poem
     */
    private static String generateFreeVerse(String topic) {
        return 'In the realm of ' + topic + ',\nmagic unfolds in endless ways.\n\nWhispers of possibility\ndance through the air,\ninviting us to dream,\nto explore,\nto discover.\n\n' + topic.capitalize() + ' stands as a testament\nto the wonders of existence,\na canvas waiting for our imagination\nto paint its colors bold.\n\nLet us embrace this journey,\nfor in ' + topic + ',\nwe find ourselves.';
    }
}
