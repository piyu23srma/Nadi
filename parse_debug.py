import re
import sys

def debug_parse():
    print("Parsing project.pbxproj to locate syntax errors...")
    try:
        with open("NadiShuddhi.xcodeproj/project.pbxproj", "r") as f:
            content = f.read()
    except Exception as e:
        print(f"Failed to read file: {e}")
        return

    # Strip comments first to simplify tokenization
    # Strip /* ... */ block comments
    # Replace with spaces to preserve line numbers/indices
    def comment_replacer(match):
        return " " * len(match.group(0))
    
    # We must be careful not to strip slashes inside quotes, but there are no comments inside quotes in our file.
    stripped = re.sub(r"/\*.*?\*/", comment_replacer, content)
    # Strip // ... line comments
    stripped = re.sub(r"//.*?\n", lambda m: "\n" + " " * (len(m.group(0)) - 1), stripped)

    # Simple tokenizer
    tokens = []
    line_map = [] # maps token index to (line_num, col_num)
    
    line = 1
    col = 1
    i = 0
    n = len(stripped)
    
    while i < n:
        char = stripped[i]
        
        if char == "\n":
            line += 1
            col = 1
            i += 1
            continue
        
        if char.isspace():
            col += 1
            i += 1
            continue
            
        # Braces, semicolons, parentheses, equals, commas
        if char in "{}();=,":
            tokens.append(char)
            line_map.append((line, col))
            col += 1
            i += 1
            continue
            
        # String literals
        if char == '"':
            start_i = i
            start_line, start_col = line, col
            i += 1
            col += 1
            string_val = ""
            closed = False
            while i < n:
                c = stripped[i]
                if c == '"':
                    closed = True
                    i += 1
                    col += 1
                    break
                elif c == "\\":
                    if i + 1 < n:
                        string_val += stripped[i+1]
                        i += 2
                        col += 2
                    else:
                        i += 1
                        col += 1
                elif c == "\n":
                    string_val += c
                    line += 1
                    col = 1
                    i += 1
                else:
                    string_val += c
                    i += 1
                    col += 1
            
            if not closed:
                print(f"Error: Unclosed double quote starting at Line {start_line}, Col {start_col}")
                return
                
            tokens.append(f'"{string_val}"')
            line_map.append((start_line, start_col))
            continue
            
        # Unquoted identifiers (barewords)
        # Can contain letters, digits, _, $, /, ., -
        start_i = i
        start_line, start_col = line, col
        bareword = ""
        while i < n:
            c = stripped[i]
            if c.isalnum() or c in "_$/.-":
                bareword += c
                i += 1
                col += 1
            else:
                break
        
        if bareword:
            tokens.append(bareword)
            line_map.append((start_line, start_col))
        else:
            # Unknown character
            print(f"Error: Unexpected character '{char}' at Line {line}, Col {col}")
            i += 1
            col += 1
            
    print(f"Tokenized successfully. Total tokens: {len(tokens)}")
    
    # Now run a simple syntactic validator on the tokens
    # OpenStep plist grammar:
    # Value = String | Dictionary | Array
    # Dictionary = "{" ( Key "=" Value ";" )* "}"
    # Array = "(" ( Value "," )* ")"
    # Key = String / Bareword
    
    token_idx = 0
    num_tokens = len(tokens)
    
    def peek():
        if token_idx < num_tokens:
            return tokens[token_idx]
        return None
        
    def consume(expected=None):
        nonlocal token_idx
        t = peek()
        if t is None:
            raise ParseError(f"Unexpected end of file. Expected: {expected or 'any token'}")
        if expected and t != expected:
            line_num, col_num = line_map[token_idx]
            raise ParseError(f"Expected '{expected}', found '{t}' at Line {line_num}, Col {col_num}")
        token_idx += 1
        return t
        
    class ParseError(Exception):
        pass
        
    def parse_value():
        t = peek()
        if t == "{":
            parse_dict()
        elif t == "(":
            parse_array()
        elif t is not None and (t.startswith('"') or t.isalnum() or any(c in t for c in "_$/.-")):
            consume()
        else:
            line_num, col_num = line_map[token_idx] if token_idx < num_tokens else (line, col)
            raise ParseError(f"Unexpected token '{t}' as a value at Line {line_num}, Col {col_num}")
            
    def parse_dict():
        consume("{")
        while peek() != "}":
            # Key
            key = peek()
            if key is None:
                raise ParseError("Unclosed dictionary at end of file")
            consume() # Consume key
            
            # Equals
            consume("=")
            
            # Value
            parse_value()
            
            # Semicolon
            consume(";")
        consume("}")
        
    def parse_array():
        consume("(")
        while peek() != ")":
            parse_value()
            if peek() == ",":
                consume(",")
            else:
                line_num, col_num = line_map[token_idx] if token_idx < num_tokens else (line, col)
                raise ParseError(f"Expected ',' or ')' in array, found '{peek()}' at Line {line_num}, Col {col_num}")
        consume(")")

    # Main parser entry
    try:
        # The file starts with a dictionary
        parse_dict()
        print("Success! The project file parsed 100% correctly with no syntax errors!")
    except ParseError as pe:
        print(f"\n--- PARSER FAILURE ---")
        print(pe)
        # Print context around failure
        fail_idx = token_idx
        start_ctx = max(0, fail_idx - 5)
        end_ctx = min(num_tokens, fail_idx + 5)
        context_tokens = []
        for idx in range(start_ctx, end_ctx):
            marker = ">>>" if idx == fail_idx else ""
            context_tokens.append(f"{marker}{tokens[idx]}")
        print("Token context:", " ".join(context_tokens))

if __name__ == "__main__":
    debug_parse()
