/**
 * Highcharts Theme for Padavan-NG
 * Light base palette optimized for both standard rendering and browser dark-mode inversion
 */
Highcharts.theme = {
    colors: ['#058DC7', '#50B432', '#ED561B', '#DDDF00', '#24CBE5', '#64E572', '#FF9655', '#FFF263', '#6AF9C4'],
    chart: {
        backgroundColor: '#FFFFFF',
        borderColor: '#CCCCCC',
        borderRadius: 5,
        borderWidth: 1,
        plotBackgroundColor: '#FAFAFA',
        plotShadow: false,
        plotBorderColor: '#DDDDDD',
        plotBorderWidth: 1
    },
    title: {
        style: {
            color: '#222222',
            fontFamily: '"Trebuchet MS", Verdana, sans-serif',
            fontWeight: 'bold',
            fontSize: '15px'
        }
    },
    subtitle: {
        style: {
            color: '#666666',
            fontFamily: '"Trebuchet MS", Verdana, sans-serif',
            fontWeight: 'bold',
            fontSize: '12px'
        }
    },
    xAxis: {
        gridLineWidth: 1,
        gridLineColor: '#EEEEEE',
        lineWidth: 1,
        lineColor: '#CCCCCC',
        tickWidth: 1,
        tickLength: 4,
        tickColor: '#CCCCCC',
        labels: {
            y: 15,
            autoRotation: false,
            style: {
                color: '#666666',
                fontFamily: '"Trebuchet MS", Verdana, sans-serif',
                fontSize: '11px'
            }
        },
        title: {
            style: {
                color: '#555555',
                fontFamily: '"Trebuchet MS", Verdana, sans-serif',
                fontWeight: 'bold',
                fontSize: '12px'
            }
        }
    },
    yAxis: {
        gridLineWidth: 1,
        gridLineColor: '#E6E6E6',
        minorGridLineWidth: 0,
        minorTickInterval: 'auto',
        lineWidth: 0,
        tickWidth: 0,
        labels: {
            x: 2,
            align: 'left',
            style: {
                color: '#666666',
                fontFamily: '"Trebuchet MS", Verdana, sans-serif',
                fontSize: '11px'
            }
        },
        title: {
            style: {
                color: '#555555',
                fontFamily: '"Trebuchet MS", Verdana, sans-serif',
                fontWeight: 'bold',
                fontSize: '12px'
            }
        }
    },
    plotOptions: {
        series: {
            shadow: false
        }
    },
    tooltip: {
        backgroundColor: 'rgba(255, 255, 255, 0.95)',
        borderColor: '#BBBBBB',
        borderWidth: 1,
        borderRadius: 3,
        shadow: false,
        style: {
            color: '#222222'
        }
    },
    legend: {
        backgroundColor: '#FFFFFF',
        borderColor: '#CCCCCC',
        borderWidth: 1,
        borderRadius: 3,
        itemStyle: {
            color: '#222222',
            fontFamily: '"Trebuchet MS", Verdana, sans-serif',
            fontWeight: 'normal',
            fontSize: '12px'
        },
        itemHoverStyle: {
            color: '#000000'
        },
        itemHiddenStyle: {
            color: '#AAAAAA'
        }
    },
    navigator: {
        margin: 10
    },
    labels: {
        style: {
            color: '#666666'
        }
    }
};

// Apply the theme
var highchartsOptions = Highcharts.setOptions(Highcharts.theme);
