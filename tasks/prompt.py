USER_PROMPT = """
You are an expert academic peer reviewer. You will be shown the abstract/content of a research paper and two peer reviews: one leaning toward acceptance and one leaning toward rejection. Your task is to determine which review is of higher quality and then make a final accept or reject decision for the paper based on the following criteria:

1. Factual Accuracy & Soundness: Does the review accurately understand the paper's contributions and limitations? Is the
critique based on sound reasoning?
2. Completeness & Coverage: Does the review address the core aspects of the paper (e.g., methodology, results, significance)?
3. Level of Detail & Specificity: Does the review provide specific examples and detailed comments rather than vague
statements?
4. Comparison with Existing Work: Does the review appropriately contextualize the paper within the existing literature and
compare it to relevant methods?
5. Constructiveness: Is the feedback helpful for the authors to improve the paper? Is the tone professional and constructive?
6. Clarity & Organization: Is the review well-structured and easy to understand?

Paper Context (Abstract/Content): {paper_context}

Review 1 (accept-leaning): {review1}  
Review 2 (reject-leaning): {review2}  

Based on the criteria above, the paper context, and the review content, analyze step-by-step: first present your reasoning enclosed in <think>...</think>, then state your final decision exactly as either <answer>accept</answer> or <answer>reject</answer>. A tie is not allowed — you must choose one definitive outcome. Do not include any text outside the <think> and <answer> tags.


Based on the criteria above, paper context and the review content, let's analyze this step by step: you should first conduct reasoning enclosed in <think> ... </think> and then state your final decision exactly as either <answer>accept</answer> or <answer>reject</answer>. A tie is not allowed — you must choose one definitive outcome. Do not include any text outside the <think> and <answer> tags.
"""
