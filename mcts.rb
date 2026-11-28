require_relative 'board'

EXPLORATION_CONSTANT = 2

#==============================================================================
# ** MCTS_TreeNode
#==============================================================================

class MCTS_TreeNode

  attr_reader   :turn
  attr_reader   :state
  attr_reader   :move
  attr_reader   :parent
  attr_reader   :children
  attr_accessor :win_count
  attr_accessor :visit_count

  def initialize(grid, turn, move = nil, parent = nil)
    @state = Board.new(grid)
    @turn = turn
    @move = move

    @parent = parent
    @children = []

    @win_count = 0
    @visit_count = 0
  end

  def root?
    @parent.nil?
  end

  def leaf?
    @children.empty?
  end

  def add_child(child_node)
    @children.push(child_node)
  end

  # Disclaimer: AI-Generated Gemini Code
  def pretty_print(max_depth = 2, prefix = "", is_last = true, depth = 0)
    return if depth > max_depth

    connector = root? ? "" : (is_last ? "└── " : "├── ")
    win_rate  = @visit_count > 0 ? (@win_count.to_f / @visit_count * 100).round(1) : 0.0
    move_str  = root? ? "ROOT" : "Move: #{@move.inspect}"

    puts "#{prefix}#{connector}[#{move_str}] (Turn: #{@turn}) | W/N: #{@win_count}/#{@visit_count} (#{win_rate}%)"

    # Sort children by visit_count descending so the most explored lines appear at the top
    sorted_children = @children.sort_by { |c| -c.visit_count }
    child_prefix    = root? ? "" : prefix + (is_last ? "    " : "│   ")

    sorted_children.each_with_index do |child, index|
      child.pretty_print(max_depth, child_prefix, index == sorted_children.size - 1, depth + 1)
    end
  end

end

def ucb(node)
  # ucb1 = w_i / n_i + sqrt(C * ln(N_i) / n_i)
  
  # w_i = Total Wins for child_i
  # n_i = Total Visits for child_i
  # C = exploration parameter (assume 2)
  # ln(N_i) = Natural log of total visits for each child according to parent  
  
  # n_i = 0 is treated as INFINITY  
  return Float::INFINITY if node.visit_count == 0
  
  win_rate = (1.0 * node.win_count / node.visit_count)
  
  exploration_bonus = 
    Math.sqrt(
      EXPLORATION_CONSTANT * 
      Math.log(node.parent.visit_count) / node.visit_count
    )  
  
  return win_rate + exploration_bonus
end

def simulate(board, turn)
  simulated_moves = []
  
  while (score = board.result).nil?
    next_move = get_candidate_moves(board).sample

    board.place(*next_move, turn)
    turn = -turn

    simulated_moves.push(next_move)
  end

  simulated_moves.each { |move| board.remove(*move) }
  
  return score
end

# TODO: Instead of iterations, define an actual exit condition (e.g. time)
def mcts(board, root_turn, iterations = 50000)
  # Initial board state is the root node
  root = MCTS_TreeNode.new(copy_2d_grid(board.grid), root_turn)

  iterations.times {
    # On each iteration, start from the root node.
    curr_node = root
    
    # Step through the tree, selecting the move with the highest UCB at each level
    # until we reach a leaf node.
    until curr_node.leaf?
      curr_node = curr_node.children.max_by { |child_node| ucb(child_node) }
    end
    
    # If the leaf node has a result, use that result for the evaluation.
    # Otherwise, expand the tree by depth one, and select a random move to simulate.
    result = curr_node.state.result

    if result.nil?
      # Expansion -- create child nodes for curr node
      candidate_moves = get_candidate_moves(curr_node.state)

      candidate_moves.each { |move|
        grid_instance = copy_2d_grid(curr_node.state.grid)

        child_node = MCTS_TreeNode.new(grid_instance, -curr_node.turn, move, curr_node)
        child_node.state.place(*move, curr_node.turn)
      
        curr_node.add_child(child_node)
      }

      # Pick a child node at random, and run a playout simulation until the end
      curr_node = curr_node.children.sample

      result = simulate(curr_node.state, curr_node.turn)
    end
   
    # Normalize result to [0, 1].
    # Win = 1.0, Draw = 0.5 and Loss = 0.0
    evaluation = (result + 1) * 0.5
    
    # If curr_node.turn == 1, this means that the parent node is -1. The
    # LAST move that was played was played by -1, and the NEXT move that
    # will be played by 1.
    #
    # So we need to score the CURRENT position from the perspective of -1.
    evaluation = 1 - evaluation if curr_node.turn == 1
  
    # Propagate the visit counts and win counts back to each parent node.
    # Evaluation flips at each level since the perspective flips. 
    until curr_node.nil?
      curr_node.visit_count += 1
      curr_node.win_count += evaluation
      
      curr_node = curr_node.parent
      evaluation = 1 - evaluation
    end
  }

  root.pretty_print(1)

  # Return the selected move and evaluation of the child node with the 
  # highest visit count.
  best_node = root.children.max_by { |child_node| child_node.visit_count }
  
  move = best_node.move
  final_evaluation = (1.0 * best_node.win_count / best_node.visit_count)

  return [move, final_evaluation]
end
