`
import IconButton from '@mui/material/IconButton'
import React, { Component } from 'react'
import RefreshIcon from '@mui/icons-material/Refresh'
import TextField from '@mui/material/TextField'
`

class ModifiableText extends Component
  constructor: (props) ->
    super props
    @state =
      value: props.value
    return

  handleChange: (event) =>
    @setState { value: event.target.value }
    @props.onChange event.target.value
    return

  handleKeyDown: (event) =>
    if event.keyCode == 13
      @props.onChange @state.value
    return

  handleClick: =>
    @props.onChange @state.value
    return

  render: ->
    valid = not @props.validator? or @props.validator(@state.value)
    <div>
      <ValidatedTextField
        value={@props.value}
        label={@props.label}
        valid={valid}
        helperText={@props.helperText}
        onChange={@handleChange}
        onKeydown={@handleKeyDown}
      />
      {
        if valid
          <IconButton color="primary" aria-label="update" onClick={@handleClick} ><RefreshIcon /></IconButton>
        else
          <IconButton disabled aria-label="update" ><RefreshIcon /></IconButton>
      }
    </div>

ValidatedTextField = (props) ->
  { value, label, valid, helperText, onChange, onKeyDown } = props
  if valid
    <TextField
      sx={{ width: '140ch' }}
      variant="outlined"
      autoFocus
      margin="normal"
      value={value}
      label={label}
      onChange={onChange}
      onKeyDown={onKeyDown}
    />
  else
    <TextField
      sx={{ width: '140ch' }}
      error
      variant="outlined"
      autoFocus
      margin="normal"
      value={value}
      label={label}
      onChange={onChange}
      helperText={helperText}
    />

export default ModifiableText
