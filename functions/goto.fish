function pkg-goto_ruby_code
  echo '# Find matching directory...
  class MatchingDirectory
    def initialize(args)
      names = args.dup
      @flags = names.any? { /^\./.match?(it) } ? IO::FNM_DOTMATCH : 0
      @base = get_base(names)
      @target = names.pop
      @filter = get_filter(names)
    end

    def find
      return @base unless @target

      list = Dir.glob("#{@base}/**/*#{@target}/", sort: false, flags: @flags)
      filter_select(list) if @filter
      return "" if list.empty?

      return list.sort_by { it.length }.first.chomp("/")
    end

    private

    def filter_select(list)
      list.select! do |path|
	path.delete_prefix(@base).delete_suffix("#{@target}/").match?(@filter)
      end
    end

    def get_filter(names)
      return nil if names.empty?

      pattern = names.map{ it.gsub(".", "[.]") }.join(".*")
      Regexp.new(pattern)
    end

    def get_base(names)
      home = ENV["HOME"]
      return home unless (first = names[0])

      if File.directory?(path = "#{home}/#{first}")
	names.shift
	return path
      end

      if (path = ENV[first]) && File.directory?(path)
	names.shift
	return path
      end

      return home
    end
  end
  puts MatchingDirectory.new(ARGV).find'
end

function pkg-goto_finds
  set output (pkg-goto_ruby_code | ruby - $argv)
  echo $output
end

function pkg-goto_found
  set --local d (pkg-goto_finds $argv) # Set to found path.
  if test -n "$d" # If path found, then cd to it.
    if builtin cd $d[1]
      if functions --query fish_greeting
        fish_greeting
      end
      return 0
    else
      echo "# Could not cd: $d" >&2
      return 1
    end
  else
    echo "# Directory not found." >&2
    return 1
  end
end

function goto
  set --local error '' # Set to '1' to indicate error.
  if argparse --name=goto 'h/help' 'v/version' -- $argv
    if test -n "$_flag_version"
      echo '3.0.0'
    else if test -n "$_flag_help"
      echo 'Usage: goto <basename>...'
    else
      if not pkg-goto_found $argv
        set error '1'
      end
    end
  else
    set error '1'
  end
  if test -n "$error"
    false
  else
    true
  end
end
