# Included in FASTA and FASTQ after defining the machine and its actions.
# The constructors pass a complete Vector from take!(buf), so Automa can
# use it directly without copying the bytes into a stream buffer.
@eval function parse_record!(record::Record, data::Vector{UInt8})
    $(CONTEXT.vars.buffer) = TranscodingStreams.Buffer(data)
    $(Automa.generate_init_code(CONTEXT, machine))
    state = (1, 1)
    $(initcode)
    $(Automa.generate_exec_code(CONTEXT, machine, actions))
    cs < 0 && throw_parser_error(data, p, linenum)
    return cs, p, found
end

# Let IOBuffer handle other AbstractVectors as before.
function parse_record!(record::Record, data::AbstractVector{UInt8})
    stream = NoopStream(IOBuffer(data), bufsize=sizeof(data))
    cs, _, found = readrecord!(stream, record, (1, 1))
    return cs, stream.state.buffer1.bufferpos, found
end
