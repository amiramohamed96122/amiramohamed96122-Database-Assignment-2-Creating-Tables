public class Solution {
    public int[] ProductExceptSelf(int[] nums) {
    // 5.2 Optimized Solution - O(1) Extra Space
    // Time Complexity: O(n)
    // Space Complexity: O(1) 
        int n = nums.Length;
        int[] answer = new int[n];

        // Calculate prefix products directly in answer
        answer[0] = 1;

        for (int i = 1; i < n; i++)
        {
            answer[i] = answer[i - 1] * nums[i - 1];
        }

        // Multiply by suffix products
        int suffix = 1;

        for (int i = n - 1; i >= 0; i--)
        {
            answer[i] *= suffix;
            suffix *= nums[i];
        }

        return answer;
    }
}