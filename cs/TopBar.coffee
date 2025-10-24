`
import AppBar from '@mui/material/AppBar'
import Tab from '@mui/material/Tab'
import Tabs from '@mui/material/Tabs'
import React from 'react'
`

TopBar = (props) ->
  [value, setValue] = React.useState(0)

  handleChange = (event, newValue) =>
    setValue newValue
    props.onChange props.tabs[newValue]
    return

  <div>
    <AppBar position="static">
      <Tabs value={value} onChange={handleChange} aria-label="demo selection">
        { <Tab label={label} key={i} /> for label, i in props.tabs }
      </Tabs>
    </AppBar>
  </div>

export default TopBar
